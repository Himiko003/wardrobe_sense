import 'dart:async';

import 'package:flutter/material.dart';

import '../config/app_config.dart';

/// Normalizes image URLs so they are always reachable from the mobile device,
/// whether testing via Wireless Debugging (any Wi-Fi LAN IP), USB cable (`127.0.0.1`),
/// or Flutter Android Emulator (`10.0.2.2`).
String? resolveImageUrl(String? rawUrl) {
  final candidates = resolveImageFallbackUrls(rawUrl);
  return candidates.isEmpty ? null : candidates.first;
}

/// Returns an ordered list of candidate URLs to try for an image, starting with
/// the dynamically discovered active host (`AppConfig.current.effectiveApiBaseUrl`).
List<String> resolveImageFallbackUrls(String? rawUrl) {
  if (rawUrl == null || rawUrl.trim().isEmpty) return const [];
  var url = rawUrl.trim().replaceAll(r'\', '/');

  // Strip accidental '/uploads/' prefix before an absolute http(s) URL
  final embeddedHttpIndex = url.indexOf('https://');
  if (embeddedHttpIndex > 0) {
    url = url.substring(embeddedHttpIndex);
  } else {
    final embeddedPlainHttp = url.indexOf('http://', 1);
    if (embeddedPlainHttp > 0 && url.contains('/uploads/http://')) {
      url = url.substring(url.indexOf('http://', 7));
    }
  }

  // 1. External CDN or Cloud storage URLs (not local backend /uploads/)
  if ((url.startsWith('http://') || url.startsWith('https://')) &&
      !url.contains('/uploads/') &&
      !url.contains('localhost') &&
      !url.contains('127.0.0.1') &&
      !url.contains('10.0.2.2')) {
    return [url];
  }

  // Determine the relative path portion (e.g. '/uploads/wardrobe/...' or '/uploads/seed/...')
  String relativePath;
  if (url.startsWith('http://') || url.startsWith('https://')) {
    final parsed = Uri.tryParse(url);
    if (parsed == null) return [url];
    final query = parsed.hasQuery ? '?${parsed.query}' : '';
    relativePath = '${parsed.path}$query';
  } else if (url.startsWith('/uploads/')) {
    relativePath = url;
  } else if (url.startsWith('uploads/')) {
    relativePath = '/$url';
  } else if (url.startsWith('/')) {
    relativePath = '/uploads$url';
  } else {
    relativePath = '/uploads/$url';
  }

  final candidateBaseUrls = <String>[
    AppConfig.current.effectiveApiBaseUrl,
    ...AppConfig.devFallbackBaseUrls,
  ];

  final results = <String>[];
  for (final apiBase in candidateBaseUrls) {
    final apiUri = Uri.tryParse(apiBase);
    if (apiUri == null) continue;
    final portPart = apiUri.hasPort ? ':${apiUri.port}' : '';
    final hostBase = '${apiUri.scheme}://${apiUri.host}$portPart';
    final candidate = '$hostBase$relativePath';
    if (!results.contains(candidate)) {
      results.add(candidate);
    }
  }

  return results.isEmpty ? [url] : results;
}

/// A drop-in replacement for `Image.network` that reacts to dynamic host
/// discovery (`AppConfig.runtimeBaseUrlNotifier`) and automatically fails over
/// across Wireless LAN, USB `127.0.0.1`, and Emulator `10.0.2.2`.
class AppNetworkImage extends StatefulWidget {
  const AppNetworkImage({
    super.key,
    required this.rawUrl,
    required this.placeholder,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  final String? rawUrl;
  final Widget placeholder;
  final BoxFit fit;
  final Alignment alignment;

  @override
  State<AppNetworkImage> createState() => _AppNetworkImageState();
}

class _AppNetworkImageState extends State<AppNetworkImage> {
  int _candidateIndex = 0;

  @override
  void initState() {
    super.initState();
    AppConfig.runtimeBaseUrlNotifier.addListener(_onHostChanged);
  }

  @override
  void dispose() {
    AppConfig.runtimeBaseUrlNotifier.removeListener(_onHostChanged);
    super.dispose();
  }

  void _onHostChanged() {
    if (mounted) {
      setState(() {
        _candidateIndex = 0;
      });
    }
  }

  @override
  void didUpdateWidget(covariant AppNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rawUrl != widget.rawUrl) {
      _candidateIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final candidates = resolveImageFallbackUrls(widget.rawUrl);
    if (candidates.isEmpty || _candidateIndex >= candidates.length) {
      return widget.placeholder;
    }

    final activeUrl = candidates[_candidateIndex];

    return Image.network(
      activeUrl,
      key: ValueKey<String>(activeUrl),
      fit: widget.fit,
      alignment: widget.alignment,
      errorBuilder: (context, error, stackTrace) {
        // Trigger parallel re-discovery in case the user switched devices/networks
        unawaited(AppConfig.discoverBestHost(forceRefresh: true));
        if (_candidateIndex + 1 < candidates.length) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _candidateIndex++;
              });
            }
          });
          return const SizedBox.expand();
        }
        return widget.placeholder;
      },
    );
  }
}
