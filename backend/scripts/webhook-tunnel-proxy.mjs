import http from 'node:http';

const BIND_HOST = '127.0.0.1';
const LISTEN_PORT = Number(process.env.TUNNEL_PROXY_PORT || 3900);
const UPSTREAM_HOST = '127.0.0.1';
const UPSTREAM_PORT = Number(process.env.BACKEND_PORT || 3000);
const MAX_BODY_BYTES = 1024 * 1024; // 1 MB
const UPSTREAM_TIMEOUT_MS = 15000;

const ALLOWED_ROUTES = new Map([
  ['POST /api/v1/payments/webhooks/xendit', { allowBody: true, allowQuery: false }],
  ['GET /api/v1/payments/return/success', { allowBody: false, allowQuery: true }],
  ['GET /api/v1/payments/return/cancel', { allowBody: false, allowQuery: true }],
  ['GET /api/v1/payments/return/failure', { allowBody: false, allowQuery: true }],
]);

function hasSuspiciousPathSequence(rawPath) {
  if (!rawPath || typeof rawPath !== 'string') return true;
  if (!rawPath.startsWith('/')) return true;
  if (rawPath.includes('\\') || rawPath.includes('\0') || rawPath.includes('..')) {
    return true;
  }
  if (rawPath.includes('//')) return true;
  if (/%2e|%2f|%5c|%00/i.test(rawPath)) return true;
  return false;
}

function sendJson(res, statusCode, payload) {
  if (res.headersSent) return;
  const body = JSON.stringify(payload);
  res.writeHead(statusCode, {
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': Buffer.byteLength(body),
    'Cache-Control': 'no-store',
  });
  res.end(body);
}

const server = http.createServer((req, res) => {
  const startedAt = Date.now();
  const method = (req.method || 'GET').toUpperCase();
  const rawUrl = req.url || '/';
  const qIndex = rawUrl.indexOf('?');
  const rawPath = qIndex === -1 ? rawUrl : rawUrl.slice(0, qIndex);
  const rawQuery = qIndex === -1 ? '' : rawUrl.slice(qIndex + 1);

  const finishLog = (status) => {
    const ms = Date.now() - startedAt;
    console.log(`[PROXY] ${new Date().toISOString()} ${method} ${rawPath} -> ${status} (${ms}ms)`);
  };

  if (hasSuspiciousPathSequence(rawPath)) {
    finishLog(403);
    return sendJson(res, 403, { statusCode: 403, message: 'Forbidden path' });
  }

  const routeKey = `${method} ${rawPath}`;
  const policy = ALLOWED_ROUTES.get(routeKey);
  if (!policy) {
    finishLog(403);
    return sendJson(res, 403, {
      statusCode: 403,
      message: 'Forbidden route or HTTP method',
    });
  }

  if (!policy.allowBody) {
    const contentLengthHeader = req.headers['content-length'];
    if (
      (contentLengthHeader && Number(contentLengthHeader) > 0) ||
      req.headers['transfer-encoding']
    ) {
      finishLog(400);
      return sendJson(res, 400, {
        statusCode: 400,
        message: 'Request body is not allowed for this route',
      });
    }
  }

  const chunks = [];
  let totalBytes = 0;
  let aborted = false;

  req.on('data', (chunk) => {
    if (aborted) return;
    if (!policy.allowBody) {
      aborted = true;
      finishLog(400);
      sendJson(res, 400, { statusCode: 400, message: 'Unexpected request body' });
      req.destroy();
      return;
    }
    totalBytes += chunk.length;
    if (totalBytes > MAX_BODY_BYTES) {
      aborted = true;
      finishLog(413);
      sendJson(res, 413, { statusCode: 413, message: 'Payload too large' });
      req.destroy();
      return;
    }
    chunks.push(chunk);
  });

  req.on('error', () => {
    if (aborted) return;
    aborted = true;
    finishLog(400);
    sendJson(res, 400, { statusCode: 400, message: 'Bad request stream' });
  });

  req.on('end', () => {
    if (aborted) return;

    const bodyBuffer = chunks.length > 0 ? Buffer.concat(chunks) : undefined;
    const forwardHeaders = {
      accept: req.headers['accept'] || 'application/json',
    };

    if (typeof req.headers['user-agent'] === 'string') {
      forwardHeaders['user-agent'] = req.headers['user-agent'];
    }
    if (policy.allowBody) {
      if (typeof req.headers['content-type'] === 'string') {
        forwardHeaders['content-type'] = req.headers['content-type'];
      }
      if (typeof req.headers['x-callback-token'] === 'string') {
        forwardHeaders['x-callback-token'] = req.headers['x-callback-token'];
      }
      if (typeof req.headers['webhook-id'] === 'string') {
        forwardHeaders['webhook-id'] = req.headers['webhook-id'];
      }
      if (bodyBuffer) {
        forwardHeaders['content-length'] = String(bodyBuffer.length);
      }
    }

    const upstreamPath =
      policy.allowQuery && rawQuery.length > 0 ? `${rawPath}?${rawQuery}` : rawPath;

    const upstreamReq = http.request(
      {
        hostname: UPSTREAM_HOST,
        port: UPSTREAM_PORT,
        path: upstreamPath,
        method,
        headers: forwardHeaders,
        timeout: UPSTREAM_TIMEOUT_MS,
      },
      (upstreamRes) => {
        const status = upstreamRes.statusCode || 502;
        const safeRespHeaders = {};
        if (typeof upstreamRes.headers['content-type'] === 'string') {
          safeRespHeaders['content-type'] = upstreamRes.headers['content-type'];
        }
        if (typeof upstreamRes.headers['content-length'] === 'string') {
          safeRespHeaders['content-length'] = upstreamRes.headers['content-length'];
        }
        finishLog(status);
        res.writeHead(status, safeRespHeaders);
        upstreamRes.pipe(res);
      },
    );

    upstreamReq.on('timeout', () => {
      upstreamReq.destroy();
      finishLog(504);
      sendJson(res, 504, { statusCode: 504, message: 'Upstream timeout' });
    });

    upstreamReq.on('error', () => {
      finishLog(502);
      sendJson(res, 502, { statusCode: 502, message: 'Upstream unavailable' });
    });

    if (bodyBuffer) {
      upstreamReq.write(bodyBuffer);
    }
    upstreamReq.end();
  });
});

server.requestTimeout = UPSTREAM_TIMEOUT_MS;
server.headersTimeout = 10000;

server.listen(LISTEN_PORT, BIND_HOST, () => {
  console.log(
    `[PROXY] Restricted tunnel reverse proxy listening on http://${BIND_HOST}:${LISTEN_PORT} -> http://${UPSTREAM_HOST}:${UPSTREAM_PORT}`,
  );
});
