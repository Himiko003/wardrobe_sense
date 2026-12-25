import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/design.dart';
import '../config/app_config.dart';

/// Interactive bottom sheet for switching or scanning development backend hosts.
/// Accessible by tapping the "API Base URL" row in ProfileScreen.
class DevHostSelectionSheet extends StatefulWidget {
  const DevHostSelectionSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      builder: (_) => const DevHostSelectionSheet(),
    );
  }

  @override
  State<DevHostSelectionSheet> createState() => _DevHostSelectionSheetState();
}

class _DevHostSelectionSheetState extends State<DevHostSelectionSheet> {
  final TextEditingController _customHostController = TextEditingController();
  final Map<String, int?> _pingResults = {};
  bool _isScanning = false;
  bool _isTestingCustom = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _customHostController.text = AppConfig.current.effectiveApiBaseUrl;
    _pingAllCandidates();
  }

  @override
  void dispose() {
    _customHostController.dispose();
    super.dispose();
  }

  Future<void> _pingAllCandidates() async {
    final candidates = AppConfig.devFallbackBaseUrls;
    for (final url in candidates) {
      final ms = await AppConfig.pingHost(url);
      if (mounted) {
        setState(() {
          _pingResults[url] = ms;
        });
      }
    }
  }

  Future<void> _scanNetwork() async {
    setState(() {
      _isScanning = true;
      _statusMessage = 'Sweeping local network & UDP broadcast...';
    });
    HapticFeedback.mediumImpact();

    try {
      final winner = await AppConfig.discoverBestHost(
        forceRefresh: true,
        timeout: const Duration(seconds: 2),
      );
      await _pingAllCandidates();
      if (mounted) {
        setState(() {
          _isScanning = false;
          _statusMessage = 'Active host: $winner';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isScanning = false;
          _statusMessage = 'Scan complete.';
        });
      }
    }
  }

  Future<void> _applyCustomHost() async {
    final text = _customHostController.text.trim();
    if (text.isEmpty) return;

    var url = text;
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }
    if (!url.endsWith('/api/v1')) {
      if (url.endsWith('/')) {
        url = '${url}api/v1';
      } else {
        url = '$url/api/v1';
      }
    }

    setState(() {
      _isTestingCustom = true;
      _statusMessage = 'Testing connectivity to $url...';
    });

    final latency = await AppConfig.pingHost(url);
    if (!mounted) return;

    setState(() {
      _isTestingCustom = false;
    });

    if (latency != null) {
      AppConfig.setRuntimeBaseUrl(url, persist: true);
      HapticFeedback.selectionClick();
      setState(() {
        _statusMessage = 'Connected ($latency ms)! Applied successfully.';
      });
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) Navigator.of(context).pop();
      });
    } else {
      setState(() {
        _statusMessage = 'Could not reach $url (Port 3000 unreachable).';
      });
    }
  }

  void _selectHost(String url) {
    AppConfig.setRuntimeBaseUrl(url, persist: true);
    HapticFeedback.selectionClick();
    _customHostController.text = url;
    setState(() {
      _statusMessage = 'Selected: $url';
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeUrl = AppConfig.current.effectiveApiBaseUrl;
    final candidates = AppConfig.devFallbackBaseUrls;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.voidBlack,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: AppColors.hairlineStrong),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.hairlineStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HOST & NETWORK MANAGER',
                        style: AppType.label(
                          size: 11,
                          weight: FontWeight.w700,
                          tracking: 1.5,
                          color: AppColors.acid,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Dynamic Debugging Setup',
                        style: AppType.body(
                          16,
                          weight: FontWeight.w700,
                          color: AppColors.bone,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: _isScanning
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.acid,
                            ),
                          )
                        : const Icon(Icons.refresh, color: AppColors.bone),
                    tooltip: 'Scan Network',
                    onPressed: _isScanning ? null : _scanNetwork,
                  ),
                ],
              ),
              const SizedBox(height: 14),

              if (_statusMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.raised,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: Text(
                    _statusMessage!,
                    style: AppType.label(
                      size: 11,
                      color: AppColors.boneDim,
                      tracking: 0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              Text(
                'DETECTED / CANDIDATE ROUTES',
                style: AppType.label(
                  size: 10,
                  weight: FontWeight.w700,
                  tracking: 1.2,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 8),

              ...candidates.map((url) {
                final isSelected = url == activeUrl;
                final latency = _pingResults[url];
                final isOnline = latency != null;

                String label = url;
                if (url.contains('10.0.2.2')) {
                  label = 'Android Emulator ($url)';
                } else if (url.contains('127.0.0.1')) {
                  label = 'USB / ADB Reverse ($url)';
                } else if (url.contains('192.168.1.33')) {
                  label = 'Local PC Ethernet/Wi-Fi ($url)';
                } else if (url.contains('localhost')) {
                  label = 'Localhost ($url)';
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => _selectHost(url),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.acid.withValues(alpha: 0.12)
                            : AppColors.overlay,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? AppColors.acid : AppColors.hairline,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isOnline
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: isOnline
                                ? (isSelected ? AppColors.acid : Colors.greenAccent)
                                : AppColors.muted,
                            size: 18,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  label,
                                  style: AppType.body(
                                    13,
                                    weight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.acid
                                        : AppColors.bone,
                                  ),
                                ),
                                if (isOnline)
                                  Text(
                                    'Reachable (${latency}ms)',
                                    style: AppType.label(
                                      size: 10,
                                      color: Colors.greenAccent,
                                    ),
                                  )
                                else
                                  Text(
                                    'Unreachable or inactive',
                                    style: AppType.label(
                                      size: 10,
                                      color: AppColors.muted,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.acid,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'ACTIVE',
                                style: AppType.label(
                                  size: 9,
                                  weight: FontWeight.w800,
                                  color: AppColors.voidBlack,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 16),
              Text(
                'CUSTOM HOST / IP (E.G. CAFE WI-FI OR HOTSPOT)',
                style: AppType.label(
                  size: 10,
                  weight: FontWeight.w700,
                  tracking: 1.2,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customHostController,
                      style: AppType.body(13, color: AppColors.bone),
                      decoration: InputDecoration(
                        hintText: 'http://192.168.x.x:3000/api/v1',
                        hintStyle: AppType.body(13, color: AppColors.muted),
                        filled: true,
                        fillColor: AppColors.overlay,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.hairline),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.hairline),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.acid),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _isTestingCustom ? null : _applyCustomHost,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.acid,
                      foregroundColor: AppColors.voidBlack,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isTestingCustom
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.voidBlack,
                            ),
                          )
                        : Text(
                            'APPLY',
                            style: AppType.label(
                              size: 11,
                              weight: FontWeight.w800,
                              color: AppColors.voidBlack,
                            ),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

