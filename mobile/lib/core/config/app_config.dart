import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../storage/secure_token_storage.dart';

enum AppEnvironment {
  development,
  staging,
  production,
  demo;

  static AppEnvironment fromString(String value) {
    return AppEnvironment.values.firstWhere(
      (environment) => environment.name == value,
      orElse: () => AppEnvironment.development,
    );
  }
}

final class AppConfig {
  const AppConfig({required this.environment, required this.apiBaseUrl});

  final AppEnvironment environment;
  final String apiBaseUrl;

  static String? _runtimeOverrideBaseUrl;

  /// Notifies listeners (e.g., [ApiClient], [AppNetworkImage], and the Dev Host Sheet)
  /// whenever the active development host is dynamically discovered or switches
  /// between Emulator (`10.0.2.2`), USB (`127.0.0.1`), or Wireless LAN (`x.x.x.x`).
  static final ValueNotifier<String?> runtimeBaseUrlNotifier =
      ValueNotifier<String?>(null);

  static final List<String> _discoveredLanBaseUrls = <String>[];
  static Future<String>? _inFlightDiscovery;
  static bool _hasLoadedPersistedHost = false;

  /// Returns the currently active API base URL (including any auto-discovered
  /// development host).
  String get effectiveApiBaseUrl => _runtimeOverrideBaseUrl ?? apiBaseUrl;

  static void setRuntimeBaseUrl(String url, {bool persist = true}) {
    final cleanUrl = url.trim();
    if (cleanUrl.isEmpty) return;

    if (!_discoveredLanBaseUrls.contains(cleanUrl) &&
        !_staticDevFallbackBaseUrls.contains(cleanUrl)) {
      _discoveredLanBaseUrls.insert(0, cleanUrl);
    }
    if (_runtimeOverrideBaseUrl != cleanUrl) {
      _runtimeOverrideBaseUrl = cleanUrl;
      runtimeBaseUrlNotifier.value = cleanUrl;
    }

    if (persist && !kIsWeb && current.environment != AppEnvironment.production) {
      unawaited(SecureTokenStorage().setDevHost(cleanUrl));
    }
  }

  bool get isDemo => environment == AppEnvironment.demo;

  bool get isProduction => environment == AppEnvironment.production;

  static const List<String> _staticDevFallbackBaseUrls = <String>[
    'http://127.0.0.1:3000/api/v1',
    'http://10.0.2.2:3000/api/v1',
    'http://192.168.1.33:3000/api/v1',
    'http://10.90.25.43:3000/api/v1',
    'http://localhost:3000/api/v1',
  ];

  /// Ordered list of candidate development base URLs, prioritizing the
  /// dynamically discovered active host first, followed by any UDP/subnet-discovered
  /// LAN IPs and standard Emulator / USB / LAN fallbacks.
  static List<String> get devFallbackBaseUrls {
    final results = <String>[
      ?_runtimeOverrideBaseUrl,
      ..._discoveredLanBaseUrls,
      ..._staticDevFallbackBaseUrls,
    ];
    final seen = <String>{};
    return results.where(seen.add).toList(growable: false);
  }

  /// Tests connectivity to a given candidate host/port and measures round-trip latency.
  static Future<int?> pingHost(String baseUrl, {Duration timeout = const Duration(milliseconds: 400)}) async {
    final uri = Uri.tryParse(baseUrl);
    if (uri == null || uri.host.isEmpty) return null;
    final port = uri.hasPort ? uri.port : 3000;

    final stopwatch = Stopwatch()..start();
    try {
      final socket = await Socket.connect(uri.host, port, timeout: timeout);
      socket.destroy();
      stopwatch.stop();
      return stopwatch.elapsedMilliseconds;
    } catch (_) {
      return null;
    }
  }

  /// Dynamically races all possible development routes in parallel:
  /// - USB cable / `adb reverse` (`127.0.0.1:3000`)
  /// - Flutter Android Emulator (`10.0.2.2:3000`)
  /// - Known Wi-Fi LAN IPs (`192.168.1.33:3000`, `10.90.25.43:3000`)
  /// - Previously persisted working host from SecureStorage
  /// - UDP LAN broadcast auto-discovery (finds the PC on any Wi-Fi)
  /// - Fast local subnet sweep fallback (for public routers with blocked UDP)
  ///
  /// Whichever route responds first (~3-25ms) wins immediately without waiting
  /// for unreachable hosts to time out.
  static Future<String> discoverBestHost({
    bool forceRefresh = false,
    Duration timeout = const Duration(milliseconds: 700),
  }) async {
    if (kIsWeb || current.isProduction) {
      return current.effectiveApiBaseUrl;
    }

    // On cold boot, try reading the last working host saved on device
    if (!_hasLoadedPersistedHost) {
      _hasLoadedPersistedHost = true;
      try {
        final saved = await SecureTokenStorage().getDevHost();
        if (saved != null && saved.trim().isNotEmpty) {
          final clean = saved.trim();
          if (!_discoveredLanBaseUrls.contains(clean)) {
            _discoveredLanBaseUrls.insert(0, clean);
          }
          if (_runtimeOverrideBaseUrl == null) {
            _runtimeOverrideBaseUrl = clean;
            runtimeBaseUrlNotifier.value = clean;
          }
        }
      } catch (_) {}
    }

    if (!forceRefresh && _runtimeOverrideBaseUrl != null) {
      return _runtimeOverrideBaseUrl!;
    }
    if (_inFlightDiscovery != null) {
      return _inFlightDiscovery!;
    }

    final discoveryFuture = _runParallelHostRace(timeout: timeout);
    _inFlightDiscovery = discoveryFuture;
    try {
      return await discoveryFuture;
    } finally {
      if (identical(_inFlightDiscovery, discoveryFuture)) {
        _inFlightDiscovery = null;
      }
    }
  }

  static Future<String> _runParallelHostRace({
    required Duration timeout,
  }) async {
    final completer = Completer<String>();
    final openSockets = <Socket>[];
    RawDatagramSocket? udpSocket;

    void completeWithWinner(String baseUrl) {
      if (!completer.isCompleted) {
        setRuntimeBaseUrl(baseUrl);
        completer.complete(baseUrl);
      }
    }

    // 1. Gather candidate URLs to race via fast TCP handshake
    final candidates = <String>{
      ..._discoveredLanBaseUrls,
      ..._staticDevFallbackBaseUrls,
    };

    final broadcastAddresses = <String>{'255.255.255.255'};
    final List<String> subnetPrefixes = [];

    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          final parts = addr.address.split('.');
          if (parts.length == 4) {
            final prefix = '${parts[0]}.${parts[1]}.${parts[2]}';
            subnetPrefixes.add(prefix);
            broadcastAddresses.add('$prefix.255');
            // Common gateway candidate (hotspot or router)
            candidates.add('http://$prefix.1:3000/api/v1');
          }
        }
      }
    } catch (_) {
      // Ignore interface enumeration errors
    }

    // 2. Fire all TCP socket probes simultaneously
    for (final candidateUrl in candidates) {
      final uri = Uri.tryParse(candidateUrl);
      if (uri == null || uri.host.isEmpty) continue;
      final port = uri.hasPort ? uri.port : 3000;

      unawaited(() async {
        try {
          final socket = await Socket.connect(
            uri.host,
            port,
            timeout: timeout,
          );
          openSockets.add(socket);
          socket.destroy();
          completeWithWinner(candidateUrl);
        } catch (_) {
          // Unreachable on this route; ignore
        }
      }());
    }

    // 3. Simultaneously fire UDP LAN broadcast discovery for dynamic Wi-Fi IPs
    unawaited(() async {
      try {
        udpSocket = await RawDatagramSocket.bind(
          InternetAddress.anyIPv4,
          0,
        );
        udpSocket!.broadcastEnabled = true;
        udpSocket!.listen((RawSocketEvent event) {
          if (event == RawSocketEvent.read) {
            final dg = udpSocket?.receive();
            if (dg == null) return;
            final message = utf8.decode(dg.data, allowMalformed: true).trim();
            if (message.startsWith('WARDROBE_SENSE_OK')) {
              final parts = message.split(':');
              final port = parts.length > 1 ? parts[1] : '3000';
              final discoveredHost = dg.address.address;
              final discoveredUrl = 'http://$discoveredHost:$port/api/v1';
              completeWithWinner(discoveredUrl);
            }
          }
        });

        final payload = utf8.encode('WARDROBE_SENSE_DISCOVER');
        for (final bcast in broadcastAddresses) {
          try {
            udpSocket?.send(payload, InternetAddress(bcast), 3000);
          } catch (_) {}
        }
      } catch (_) {
        // Ignore UDP errors if restricted
      }
    }());

    // 4. Subnet Sweep fallback: if no winner within 350ms and phone is on Wi-Fi,
    // sweep the phone's local /24 subnet (e.g. 192.168.1.1 .. 192.168.1.254)
    Timer(const Duration(milliseconds: 350), () {
      if (!completer.isCompleted && subnetPrefixes.isNotEmpty) {
        for (final prefix in subnetPrefixes) {
          if (prefix.startsWith('127') || prefix.startsWith('10.0.2')) continue;
          for (int i = 2; i < 255; i++) {
            if (completer.isCompleted) break;
            final host = '$prefix.$i';
            unawaited(() async {
              try {
                final s = await Socket.connect(host, 3000, timeout: const Duration(milliseconds: 300));
                s.destroy();
                completeWithWinner('http://$host:3000/api/v1');
              } catch (_) {}
            }());
          }
        }
      }
    });

    // 5. Wait for the fastest responder or timeout
    final timer = Timer(timeout, () {
      if (!completer.isCompleted) {
        completer.complete(current.effectiveApiBaseUrl);
      }
    });

    try {
      return await completer.future;
    } finally {
      timer.cancel();
      for (final s in openSockets) {
        try {
          s.destroy();
        } catch (_) {}
      }
      try {
        udpSocket?.close();
      } catch (_) {}
    }
  }

  static String _resolveDefaultBaseUrl() {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) {
      return fromEnv;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://127.0.0.1:3000/api/v1';
    }
    return 'http://localhost:3000/api/v1';
  }

  static final AppConfig current = AppConfig(
    environment: AppEnvironment.fromString(
      const String.fromEnvironment('APP_ENV', defaultValue: 'development'),
    ),
    apiBaseUrl: _resolveDefaultBaseUrl(),
  );
}
