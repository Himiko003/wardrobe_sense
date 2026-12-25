import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../data/models/user_address_model.dart';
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
  final _cityController = TextEditingController();
  final _provinceController = TextEditingController();
  final _postalCodeController = TextEditingController();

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
    _cityController.dispose();
    _provinceController.dispose();
    _postalCodeController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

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
              // Handle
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

              // Title
              Text(
                _isEditing
                    ? 'Edit Shipping Address'
                    : (l10n?.addNewAddress ?? 'Add Shipping Address'),
                style: AppType.heading(24, weight: FontWeight.w700, color: AppColors.primaryTypographyInk),
              ),
              const SizedBox(height: 14),

              // Label preset chips + custom label field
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

              AppTextField(
                label: l10n?.streetAddress ?? 'Street Address',
                hint: 'e.g. Jl. Senopati No. 45, Kebayoran Baru',
                controller: _streetController,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: l10n?.city ?? 'City',
                      hint: 'e.g. Jakarta Selatan',
                      controller: _cityController,
                      validator: (val) =>
                          val == null || val.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: l10n?.postalCode ?? 'Postal Code',
                      hint: 'e.g. 12190',
                      keyboardType: TextInputType.number,
                      controller: _postalCodeController,
                      validator: (val) =>
                          val == null || val.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              AppTextField(
                label: l10n?.province ?? 'Province',
                hint: 'e.g. DKI Jakarta',
                controller: _provinceController,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Default Switch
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

