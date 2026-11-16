import 'dart:ui' as ui;

/// Loads and caches compiled fragment programs. Returns `null` when shaders
/// are unsupported (older devices, test environment) so callers can fall back
/// to a static painter instead of crashing.
abstract final class ShaderLibrary {
  static const String aurora = 'shaders/aurora.frag';
  static const String grain = 'shaders/grain.frag';
  static const String orb = 'shaders/orb.frag';

  static final Map<String, Future<ui.FragmentProgram?>> _cache = {};

  static Future<ui.FragmentProgram?> load(String asset) {
    return _cache.putIfAbsent(asset, () async {
      try {
        return await ui.FragmentProgram.fromAsset(asset);
      } catch (_) {
        return null;
      }
    });
  }
}

