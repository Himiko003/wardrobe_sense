import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../data/models/user_address_model.dart';
import '../../data/repositories/region_repository.dart';
import '../providers/checkout_providers.dart';

class AddAddressSheet extends ConsumerStatefulWidget {
  const AddAddressSheet({super.key, this.initialAddress});

  final UserAddressModel? initialAddress;

  static Future<String?> show(
    BuildContext context, {
    UserAddressModel? initialAddress,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: AppColors.primaryCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.md)),
      ),
      builder: (ctx) => AddAddressSheet(initialAddress: initialAddress),
    );
  }

  @override
  ConsumerState<AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends ConsumerState<AddAddressSheet> {
  static const _presetLabels = <String>['Home', 'Office', 'Studio'];

  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _streetController = TextEditingController();
  final _subdistrictController = TextEditingController();
  final _districtController = TextEditingController();
  final _cityController = TextEditingController();
  final _provinceController = TextEditingController();
  final _postalCodeController = TextEditingController();

  RegionItem? _selectedProvince;
  RegionItem? _selectedRegency;
  RegionItem? _selectedDistrict;
  RegionItem? _selectedVillage;

  bool _manualMode = false;
  bool _attemptedInitialProvinceSync = false;
  bool _attemptedInitialRegencySync = false;
  bool _attemptedInitialDistrictSync = false;
  bool _attemptedInitialVillageSync = false;

  bool _isDefault = true;
  bool _isLoading = false;

  bool get _isEditing => widget.initialAddress != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialAddress;
    if (initial != null) {
      _labelController.text = initial.label;
      _nameController.text = initial.recipientName;
      _phoneController.text = initial.phoneNumber;
      _streetController.text = initial.streetAddress;
      _subdistrictController.text = initial.subdistrict ?? '';
      _districtController.text = initial.district ?? '';
      _cityController.text = initial.city;
      _provinceController.text = initial.province;
      _postalCodeController.text = initial.postalCode;
      _isDefault = initial.isDefault;
    } else {
      _labelController.text = 'Home';
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _subdistrictController.dispose();
    _districtController.dispose();
    _cityController.dispose();
    _provinceController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  String _normalizeName(String raw) {
    return raw
        .trim()
        .toLowerCase()
        .replaceFirst(RegExp(r'^(kota administrasi|kota|kab\.|kabupaten)\s+'), '')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  RegionItem? _matchRegion(List<RegionItem> items, String target) {
    final trimmed = target.trim().toLowerCase();
    if (trimmed.isEmpty) return null;
    for (final item in items) {
      if (item.name.toLowerCase() == trimmed) return item;
    }
    final normalizedTarget = _normalizeName(target);
    for (final item in items) {
      if (_normalizeName(item.name) == normalizedTarget) return item;
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    try {
      final label = _labelController.text.trim();
      final payload = {
        'label': label.isEmpty ? 'Home' : label,
        'recipientName': _nameController.text.trim(),
        'phoneNumber': _phoneController.text.trim(),
        'streetAddress': _streetController.text.trim(),
        if (_subdistrictController.text.trim().isNotEmpty)
          'subdistrict': _subdistrictController.text.trim(),
        if (_districtController.text.trim().isNotEmpty)
          'district': _districtController.text.trim(),
        'city': _cityController.text.trim(),
        'province': _provinceController.text.trim(),
        'postalCode': _postalCodeController.text.trim(),
        'country': widget.initialAddress?.country ?? 'ID',
        'isDefault': _isDefault,
      };

      final saved = _isEditing
          ? await ref
              .read(addressesProvider.notifier)
              .updateAddress(widget.initialAddress!.id, payload)
          : await ref.read(addressesProvider.notifier).addAddress(payload);
      ref.read(selectedAddressIdProvider.notifier).state = saved.id;

      if (mounted) {
        Navigator.of(context).pop(saved.id);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save address: $e'),
            backgroundColor: AppColors.deepLuxuryAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _syncInitialSelections({
    required List<RegionItem>? provinces,
    required List<RegionItem>? regencies,
    required List<RegionItem>? districts,
    required List<RegionItem>? villages,
  }) {
    final initial = widget.initialAddress;
    if (initial == null) return;

    if (!_attemptedInitialProvinceSync && provinces != null) {
      _attemptedInitialProvinceSync = true;
      final match = _matchRegion(provinces, initial.province);
      if (match != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          setState(() {
            _selectedProvince = match;
            _provinceController.text = match.name;
          });
        });
      }
    }

    if (!_attemptedInitialRegencySync &&
        _selectedProvince != null &&
        regencies != null) {
      _attemptedInitialRegencySync = true;
      final match = _matchRegion(regencies, initial.city);
      if (match != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          setState(() {
            _selectedRegency = match;
            _cityController.text = match.name;
          });
        });
      }
    }

    if (!_attemptedInitialDistrictSync &&
        _selectedRegency != null &&
        districts != null &&
        (initial.district ?? '').trim().isNotEmpty) {
      _attemptedInitialDistrictSync = true;
      final match = _matchRegion(districts, initial.district!);
      if (match != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          setState(() {
            _selectedDistrict = match;
            _districtController.text = match.name;
          });
        });
      }
    }

    if (!_attemptedInitialVillageSync &&
        _selectedDistrict != null &&
        villages != null &&
        (initial.subdistrict ?? '').trim().isNotEmpty) {
      _attemptedInitialVillageSync = true;
      final match = _matchRegion(villages, initial.subdistrict!);
      if (match != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          setState(() {
            _selectedVillage = match;
            _subdistrictController.text = match.name;
          });
        });
      }
    }
  }

  Future<void> _openRegionPicker({
    required String title,
    required List<RegionItem> items,
    required RegionItem? selected,
    required ValueChanged<RegionItem> onSelected,
  }) async {
    final picked = await showModalBottomSheet<RegionItem>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.primaryCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.md)),
      ),
      builder: (ctx) => _SearchableRegionPickerSheet(
        title: title,
        items: items,
        selected: selected,
      ),
    );

    if (picked != null && mounted) {
      onSelected(picked);
    }
  }

  Widget _buildRegionDropdown({
    required String label,
    required String hint,
    required RegionItem? value,
    required AsyncValue<List<RegionItem>>? asyncItems,
    required bool enabled,
    required ValueChanged<RegionItem?> onChanged,
    VoidCallback? onRetry,
    bool isRequired = true,
  }) {
    final items = asyncItems?.value ?? const <RegionItem>[];
    final isLoading = enabled && (asyncItems?.isLoading ?? false);
    final hasError = enabled && (asyncItems?.hasError ?? false);
    final safeValue = value != null && items.contains(value) ? value : null;
    final canOpen = enabled && !isLoading && !hasError && items.isNotEmpty;
    final effectiveHintText = !enabled
        ? hint
        : isLoading
            ? 'Loading...'
            : hasError
                ? 'Failed to load — tap retry or input manual'
                : hint;
    final textStyle = AppType.body(14, color: AppColors.primaryTypographyInk);
    final hintStyle = AppType.body(14, color: AppColors.secondaryMutedText);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppType.label(
            size: 10.5,
            weight: FontWeight.w700,
            tracking: 1.1,
            color: AppColors.secondaryMutedText,
          ),
        ),
        const SizedBox(height: 6),
        FormField<RegionItem>(
          key: ValueKey('region_field_${label}_${safeValue?.id ?? 'none'}'),
          initialValue: safeValue,
          validator: (val) {
            if (!isRequired) return null;
            if (val == null) return 'Required';
            return null;
          },
          builder: (field) {
            return InkWell(
              borderRadius: BorderRadius.circular(AppRadius.xs),
              onTap: canOpen
                  ? () => _openRegionPicker(
                        title: label,
                        items: items,
                        selected: safeValue,
                        onSelected: (item) {
                          field.didChange(item);
                          onChanged(item);
                        },
                      )
                  : null,
              child: InputDecorator(
                decoration: InputDecoration(
                  filled: true,
                  fillColor: enabled
                      ? AppColors.secondarySurface
                      : AppColors.secondarySurface.withValues(alpha: 0.5),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  errorText: field.errorText,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    borderSide:
                        const BorderSide(color: AppColors.hairlineDivider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    borderSide:
                        const BorderSide(color: AppColors.hairlineDivider),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    borderSide: const BorderSide(
                      color: AppColors.deepLuxuryAccent,
                      width: 1.2,
                    ),
                  ),
                  suffixIcon: isLoading
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.deepLuxuryAccent,
                            ),
                          ),
                        )
                      : hasError && onRetry != null
                          ? IconButton(
                              tooltip: 'Retry',
                              onPressed: onRetry,
                              icon: const Icon(
                                Icons.refresh_rounded,
                                size: 18,
                                color: AppColors.deepLuxuryAccent,
                              ),
                            )
                          : Icon(
                              Icons.arrow_drop_down_rounded,
                              size: 22,
                              color: canOpen
                                  ? AppColors.primaryTypographyInk
                                  : AppColors.secondaryMutedText
                                      .withValues(alpha: 0.6),
                            ),
                ),
                child: Text(
                  safeValue != null ? safeValue.name : effectiveHintText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: safeValue != null ? textStyle : hintStyle,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final provincesAsync = ref.watch(provincesProvider);
    final regenciesAsync = _selectedProvince != null
        ? ref.watch(regenciesProvider(_selectedProvince!.id))
        : null;
    final districtsAsync = _selectedRegency != null
        ? ref.watch(districtsProvider(_selectedRegency!.id))
        : null;
    final villagesAsync = _selectedDistrict != null
        ? ref.watch(villagesProvider(_selectedDistrict!.id))
        : null;

    _syncInitialSelections(
      provinces: provincesAsync.value,
      regencies: regenciesAsync?.value,
      districts: districtsAsync?.value,
      villages: villagesAsync?.value,
    );

    final showManualInputs = _manualMode || provincesAsync.hasError;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 3,
                  decoration: BoxDecoration(
                    color: AppColors.hairlineDivider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              Text(
                _isEditing
                    ? 'Edit Shipping Address'
                    : (l10n?.addNewAddress ?? 'Add Shipping Address'),
                style: AppType.heading(
                  24,
                  weight: FontWeight.w700,
                  color: AppColors.primaryTypographyInk,
                ),
              ),
              const SizedBox(height: 14),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _presetLabels.map((preset) {
                  final selected = _labelController.text.trim().toLowerCase() ==
                      preset.toLowerCase();
                  return AppChip(
                    label: preset,
                    selected: selected,
                    onTap: () => setState(() => _labelController.text = preset),
                  );
                }).toList(growable: false),
              ),
              const SizedBox(height: 12),

              AppTextField(
                label: 'Address Label',
                hint: 'e.g. Home, Office, Studio',
                controller: _labelController,
                onChanged: (_) => setState(() {}),
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              AppTextField(
                label: l10n?.recipientName ?? 'Recipient Name',
                hint: 'e.g. Febriyan pratama',
                controller: _nameController,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              AppTextField(
                label: l10n?.phoneNumber ?? 'Phone Number',
                hint: 'e.g. 08123456789',
                keyboardType: TextInputType.phone,
                controller: _phoneController,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      'REGION / AREA',
                      style: AppType.label(
                        size: 10.5,
                        weight: FontWeight.w700,
                        tracking: 1.1,
                        color: AppColors.deepLuxuryAccent,
                      ),
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () =>
                        setState(() => _manualMode = !_manualMode),
                    child: Text(
                      showManualInputs ? 'Use Dropdowns' : 'Input Manual',
                      style: AppType.label(
                        size: 11,
                        weight: FontWeight.w600,
                        color: AppColors.deepLuxuryAccent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (showManualInputs) ...[
                AppTextField(
                  label: l10n?.province ?? 'Province',
                  hint: 'e.g. DKI Jakarta',
                  controller: _provinceController,
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: l10n?.city ?? 'City / Regency',
                  hint: 'e.g. Kota Jakarta Selatan',
                  controller: _cityController,
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'District (Kecamatan)',
                        hint: 'e.g. Kebayoran Baru',
                        controller: _districtController,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        label: 'Subdistrict (Kelurahan)',
                        hint: 'e.g. Senayan',
                        controller: _subdistrictController,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                _buildRegionDropdown(
                  label: l10n?.province ?? 'Province',
                  hint: 'Select Province',
                  value: _selectedProvince,
                  asyncItems: provincesAsync,
                  enabled: true,
                  onRetry: () => ref.invalidate(provincesProvider),
                  onChanged: (province) {
                    setState(() {
                      _selectedProvince = province;
                      _provinceController.text = province?.name ?? '';
                      _selectedRegency = null;
                      _selectedDistrict = null;
                      _selectedVillage = null;
                      _cityController.clear();
                      _districtController.clear();
                      _subdistrictController.clear();
                    });
                  },
                ),
                const SizedBox(height: 12),
                _buildRegionDropdown(
                  label: l10n?.city ?? 'City / Regency',
                  hint: _selectedProvince == null
                      ? 'Select Province first'
                      : 'Select City / Regency',
                  value: _selectedRegency,
                  asyncItems: regenciesAsync,
                  enabled: _selectedProvince != null,
                  onRetry: _selectedProvince != null
                      ? () => ref.invalidate(
                            regenciesProvider(_selectedProvince!.id),
                          )
                      : null,
                  onChanged: (regency) {
                    setState(() {
                      _selectedRegency = regency;
                      _cityController.text = regency?.name ?? '';
                      _selectedDistrict = null;
                      _selectedVillage = null;
                      _districtController.clear();
                      _subdistrictController.clear();
                    });
                  },
                ),
                const SizedBox(height: 12),
                _buildRegionDropdown(
                  label: 'District (Kecamatan)',
                  hint: _selectedRegency == null
                      ? 'Select City first'
                      : 'Select District (Kecamatan)',
                  value: _selectedDistrict,
                  asyncItems: districtsAsync,
                  enabled: _selectedRegency != null,
                  onRetry: _selectedRegency != null
                      ? () => ref.invalidate(
                            districtsProvider(_selectedRegency!.id),
                          )
                      : null,
                  onChanged: (district) {
                    setState(() {
                      _selectedDistrict = district;
                      _districtController.text = district?.name ?? '';
                      _selectedVillage = null;
                      _subdistrictController.clear();
                    });
                  },
                ),
                const SizedBox(height: 12),
                _buildRegionDropdown(
                  label: 'Subdistrict (Kelurahan)',
                  hint: _selectedDistrict == null
                      ? 'Select District first'
                      : 'Select Subdistrict (Kelurahan)',
                  value: _selectedVillage,
                  asyncItems: villagesAsync,
                  enabled: _selectedDistrict != null,
                  onRetry: _selectedDistrict != null
                      ? () => ref.invalidate(
                            villagesProvider(_selectedDistrict!.id),
                          )
                      : null,
                  onChanged: (village) {
                    setState(() {
                      _selectedVillage = village;
                      _subdistrictController.text = village?.name ?? '';
                    });
                  },
                ),
              ],
              const SizedBox(height: 12),

              AppTextField(
                label: l10n?.streetAddress ?? 'Street Address',
                hint: 'e.g. Jl. Senopati No. 45, RT 01/RW 02',
                controller: _streetController,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              AppTextField(
                label: l10n?.postalCode ?? 'Postal Code',
                hint: 'e.g. 12190',
                keyboardType: TextInputType.number,
                controller: _postalCodeController,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                activeTrackColor: AppColors.primaryBrandAccent,
                activeThumbColor: AppColors.deepLuxuryAccent,
                title: Text(
                  l10n?.setAsDefault ?? 'Set as Default Address',
                  style: AppType.body(13.5, color: AppColors.primaryTypographyInk),
                ),
                value: _isDefault,
                onChanged: (val) => setState(() => _isDefault = val),
              ),
              const SizedBox(height: 20),

              PrimaryButton(
                label: _isEditing
                    ? 'SAVE ADDRESS CHANGES'
                    : (l10n?.saveAddress.toUpperCase() ?? 'SAVE ADDRESS'),
                useMonoArrow: true,
                isLoading: _isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchableRegionPickerSheet extends StatefulWidget {
  const _SearchableRegionPickerSheet({
    required this.title,
    required this.items,
    required this.selected,
  });

  final String title;
  final List<RegionItem> items;
  final RegionItem? selected;

  @override
  State<_SearchableRegionPickerSheet> createState() =>
      _SearchableRegionPickerSheetState();
}

class _SearchableRegionPickerSheetState
    extends State<_SearchableRegionPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = _query.trim().toLowerCase();
    final filtered = normalizedQuery.isEmpty
        ? widget.items
        : widget.items
            .where((item) => item.name.toLowerCase().contains(normalizedQuery))
            .toList(growable: false);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.75;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 36,
                  height: 3,
                  decoration: BoxDecoration(
                    color: AppColors.hairlineDivider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        style: AppType.heading(
                          20,
                          weight: FontWeight.w700,
                          color: AppColors.primaryTypographyInk,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.primaryTypographyInk,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: AppType.body(
                    14,
                    color: AppColors.primaryTypographyInk,
                  ),
                  onChanged: (val) => setState(() => _query = val),
                  decoration: InputDecoration(
                    hintText: 'Search ${widget.title.toLowerCase()}...',
                    hintStyle: AppType.body(
                      14,
                      color: AppColors.secondaryMutedText,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: AppColors.secondaryMutedText,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.secondaryMutedText,
                            ),
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.secondarySurface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                      borderSide: const BorderSide(
                        color: AppColors.hairlineDivider,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                      borderSide: const BorderSide(
                        color: AppColors.hairlineDivider,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                      borderSide: const BorderSide(
                        color: AppColors.deepLuxuryAccent,
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
              const Divider(height: 1, color: AppColors.hairlineDivider),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 32,
                  ),
                  child: Text(
                    'No results for "${_query.trim()}"',
                    textAlign: TextAlign.center,
                    style: AppType.body(
                      14,
                      color: AppColors.secondaryMutedText,
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const Divider(
                      height: 1,
                      indent: 20,
                      endIndent: 20,
                      color: AppColors.hairlineDivider,
                    ),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final isSelected = item == widget.selected;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 2,
                        ),
                        tileColor: isSelected
                            ? AppColors.sageSurfaceTint.withValues(alpha: 0.65)
                            : Colors.transparent,
                        title: Text(
                          item.name,
                          style: AppType.body(
                            14,
                            weight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: isSelected
                                ? AppColors.deepLuxuryAccent
                                : AppColors.primaryTypographyInk,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: AppColors.deepLuxuryAccent,
                              )
                            : null,
                        onTap: () => Navigator.of(context).pop(item),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
