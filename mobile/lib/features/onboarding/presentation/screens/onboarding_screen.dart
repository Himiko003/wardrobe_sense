import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/widgets/language_selector_button.dart';
import '../../../../design/design.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../../../stylist/presentation/providers/stylist_providers.dart';
import '../../../wardrobe/data/models/wardrobe_enums.dart';
import '../widgets/color_swatch_card.dart';
import '../widgets/curator_id_card.dart';
import '../widgets/harmonic_palette_bar.dart';
import '../widgets/occasion_context_card.dart';
import '../widgets/onboarding_stepper_bar.dart';
import '../widgets/style_archetype_card.dart';

class OnboardingColorItem {
  const OnboardingColorItem({
    required this.name,
    required this.color,
    required this.shadeDescription,
  });

  final String name;
  final Color color;
  final String shadeDescription;
}

class OnboardingStyleItem {
  const OnboardingStyleItem({
    required this.style,
    required this.title,
    required this.vibe,
    required this.description,
    required this.icon,
  });

  final WardrobeStyle style;
  final String title;
  final String vibe;
  final String description;
  final IconData icon;
}

class OnboardingOccasionItem {
  const OnboardingOccasionItem({
    required this.occasion,
    required this.title,
    required this.contextVibe,
    required this.description,
    required this.icon,
  });

  final WardrobeOccasion occasion;
  final String title;
  final String contextVibe;
  final String description;
  final IconData icon;
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isSubmitting = false;

  late final TextEditingController _displayNameController;

  // Selected Style Archetypes (Default to 2 balanced styles)
  final Set<WardrobeStyle> _selectedStyles = {
    WardrobeStyle.minimal,
    WardrobeStyle.casual,
  };

  // Selected Colors (Default palette)
  final Set<String> _selectedColorNames = {
    'Noir Void',
    'Chalk White',
    'Charcoal',
    'Midnight Navy',
  };

  // Selected Occasions
  final Set<WardrobeOccasion> _selectedOccasions = {
    WardrobeOccasion.daily,
    WardrobeOccasion.work,
    WardrobeOccasion.casual,
  };

  static const List<OnboardingColorItem> _availableColors = [
    OnboardingColorItem(
      name: 'Noir Void',
      color: Color(0xFF0D0D0E),
      shadeDescription: 'Obsidian black',
    ),
    OnboardingColorItem(
      name: 'Chalk White',
      color: Color(0xFFF7F6F2),
      shadeDescription: 'Raw off-white',
    ),
    OnboardingColorItem(
      name: 'Charcoal',
      color: Color(0xFF2E2F33),
      shadeDescription: 'Matte dark slate',
    ),
    OnboardingColorItem(
      name: 'Midnight Navy',
      color: Color(0xFF172033),
      shadeDescription: 'Deep oceanic navy',
    ),
    OnboardingColorItem(
      name: 'Ecru Cream',
      color: Color(0xFFECE5D6),
      shadeDescription: 'Unbleached cashmere',
    ),
    OnboardingColorItem(
      name: 'Sand Beige',
      color: Color(0xFFD2C4AE),
      shadeDescription: 'Desert travertine',
    ),
    OnboardingColorItem(
      name: 'Military Olive',
      color: Color(0xFF4F5643),
      shadeDescription: 'Muted sage olive',
    ),
    OnboardingColorItem(
      name: 'Espresso',
      color: Color(0xFF453127),
      shadeDescription: 'Dark roasted leather',
    ),
    OnboardingColorItem(
      name: 'Titanium Gray',
      color: Color(0xFF787C85),
      shadeDescription: 'Brushed metal gray',
    ),
    OnboardingColorItem(
      name: 'Merlot Wine',
      color: Color(0xFF521727),
      shadeDescription: 'Rich deep burgundy',
    ),
    OnboardingColorItem(
      name: 'Indigo Denim',
      color: Color(0xFF3B5B7E),
      shadeDescription: 'Washed raw indigo',
    ),
    OnboardingColorItem(
      name: 'Desert Khaki',
      color: Color(0xFF9E8F76),
      shadeDescription: 'Classic gabardine',
    ),
  ];

  static const List<OnboardingStyleItem> _availableStyles = [
    OnboardingStyleItem(
      style: WardrobeStyle.minimal,
      title: 'Minimal',
      vibe: 'Reduced Volume',
      description: 'Clean architectural lines, tonal purity & zero noise.',
      icon: Icons.crop_square_rounded,
    ),
    OnboardingStyleItem(
      style: WardrobeStyle.streetwear,
      title: 'Streetwear',
      vibe: 'Culture & Drape',
      description: 'Boxy silhouettes, drop shoulders & subcultural pulse.',
      icon: Icons.layers_outlined,
    ),
    OnboardingStyleItem(
      style: WardrobeStyle.smartCasual,
      title: 'Smart Casual',
      vibe: 'Fluid Transit',
      description: 'Relaxed tailoring, fine knits & seamless day-to-night flow.',
      icon: Icons.style_outlined,
    ),
    OnboardingStyleItem(
      style: WardrobeStyle.formal,
      title: 'Formal',
      vibe: 'Sharp Precision',
      description: 'Structured wool blazers, crisp collars & sharp elegance.',
      icon: Icons.dry_cleaning_outlined,
    ),
    OnboardingStyleItem(
      style: WardrobeStyle.casual,
      title: 'Casual Essential',
      vibe: 'Off-Duty Ease',
      description: 'Elevated staples, washed jersey & effortless daily comfort.',
      icon: Icons.checkroom_outlined,
    ),
    OnboardingStyleItem(
      style: WardrobeStyle.vintage,
      title: 'Vintage & Retro',
      vibe: 'Archival Soul',
      description: 'Faded denim, heritage jackets & character-rich textiles.',
      icon: Icons.history_toggle_off_outlined,
    ),
    OnboardingStyleItem(
      style: WardrobeStyle.workwear,
      title: 'Workwear',
      vibe: 'Utilitarian Duty',
      description: 'Heavy duck canvas, raw selvedge & functional cuts.',
      icon: Icons.handyman_outlined,
    ),
    OnboardingStyleItem(
      style: WardrobeStyle.sporty,
      title: 'Sport & Tech',
      vibe: 'Kinetic Motion',
      description: 'Performance ripstop, aerodynamic mesh & technical flex.',
      icon: Icons.directions_run_outlined,
    ),
    OnboardingStyleItem(
      style: WardrobeStyle.preppy,
      title: 'Preppy',
      vibe: 'Collegiate Tailoring',
      description: 'Cable-knit cardigans, oxford button-downs & loafers.',
      icon: Icons.school_outlined,
    ),
  ];

  static const List<OnboardingOccasionItem> _availableOccasions = [
    OnboardingOccasionItem(
      occasion: WardrobeOccasion.daily,
      title: 'Daily Life',
      contextVibe: 'Everyday Baseline',
      description: 'Neighborhood coffee, running errands & city navigation.',
      icon: Icons.wb_sunny_outlined,
    ),
    OnboardingOccasionItem(
      occasion: WardrobeOccasion.work,
      title: 'Studio & Work',
      contextVibe: 'Professional Focus',
      description: 'Creative studio sessions, briefings & office presence.',
      icon: Icons.business_center_outlined,
    ),
    OnboardingOccasionItem(
      occasion: WardrobeOccasion.campus,
      title: 'Campus & Academia',
      contextVibe: 'Academic Motion',
      description: 'Lecture halls, library study & active mobility.',
      icon: Icons.school_outlined,
    ),
    OnboardingOccasionItem(
      occasion: WardrobeOccasion.casual,
      title: 'Weekend Casual',
      contextVibe: 'Off-Duty Ease',
      description: 'Relaxed brunches, exhibitions & casual downtime.',
      icon: Icons.weekend_outlined,
    ),
    OnboardingOccasionItem(
      occasion: WardrobeOccasion.dinner,
      title: 'Evening Dining',
      contextVibe: 'Night Gastronomy',
      description: 'Bistro reservations, cocktail bars & culinary tables.',
      icon: Icons.restaurant_outlined,
    ),
    OnboardingOccasionItem(
      occasion: WardrobeOccasion.formalEvent,
      title: 'Formal Ceremonies',
      contextVibe: 'Ceremonial Elegance',
      description: 'Weddings, galas, art openings & high ceremonies.',
      icon: Icons.celebration_outlined,
    ),
    OnboardingOccasionItem(
      occasion: WardrobeOccasion.party,
      title: 'Nightlife & Events',
      contextVibe: 'After-Dark Pulse',
      description: 'Club gatherings, nightlife & energetic parties.',
      icon: Icons.nightlife_outlined,
    ),
    OnboardingOccasionItem(
      occasion: WardrobeOccasion.travel,
      title: 'Transit & Travel',
      contextVibe: 'Long-Haul Transit',
      description: 'Airports, trains & compact capsule packing.',
      icon: Icons.flight_takeoff_outlined,
    ),
    OnboardingOccasionItem(
      occasion: WardrobeOccasion.sport,
      title: 'Active & Training',
      contextVibe: 'Kinetic Training',
      description: 'Gym sessions, running tracks & high-exertion sport.',
      icon: Icons.fitness_center_outlined,
    ),
    OnboardingOccasionItem(
      occasion: WardrobeOccasion.outdoor,
      title: 'Outdoor & Weather',
      contextVibe: 'All-Weather Nature',
      description: 'Trail walks, open elements & technical outer layers.',
      icon: Icons.forest_outlined,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _displayNameController = TextEditingController();
    _displayNameController.addListener(_onDisplayNameChanged);
    Future.microtask(_loadExistingPreferences);
  }

  Future<void> _loadExistingPreferences() async {
    final authState = ref.read(authControllerProvider);
    if (authState case AuthStateAuthenticated(:final displayName)) {
      if (displayName != null &&
          displayName.isNotEmpty &&
          _displayNameController.text.isEmpty) {
        _displayNameController.text = displayName;
      }
    }

    try {
      final prefs = await ref.read(authRepositoryProvider).getPreferences();
      if (!mounted) return;
      setState(() {
        if (prefs.preferredStyles.isNotEmpty) {
          final parsedStyles = prefs.preferredStyles
              .map(_parseStyleFromApi)
              .whereType<WardrobeStyle>()
              .toSet();
          if (parsedStyles.isNotEmpty) {
            _selectedStyles
              ..clear()
              ..addAll(parsedStyles);
          }
        }
        if (prefs.preferredColors.isNotEmpty) {
          _selectedColorNames
            ..clear()
            ..addAll(prefs.preferredColors);
        }
        if (prefs.occasions.isNotEmpty) {
          final parsedOccasions = prefs.occasions
              .map(_parseOccasionFromApi)
              .whereType<WardrobeOccasion>()
              .toSet();
          if (parsedOccasions.isNotEmpty) {
            _selectedOccasions
              ..clear()
              ..addAll(parsedOccasions);
          }
        }
      });
    } catch (_) {
      // Keep default selections when offline or uninitialized.
    }
  }

  String _styleToApi(WardrobeStyle style) {
    return switch (style) {
      WardrobeStyle.casual => 'CASUAL',
      WardrobeStyle.smartCasual => 'SMART_CASUAL',
      WardrobeStyle.formal => 'FORMAL',
      WardrobeStyle.streetwear => 'STREETWEAR',
      WardrobeStyle.sporty => 'SPORTY',
      WardrobeStyle.minimal => 'MINIMAL',
      WardrobeStyle.vintage => 'VINTAGE',
      WardrobeStyle.workwear => 'WORKWEAR',
      WardrobeStyle.preppy => 'PREPPY',
      WardrobeStyle.other => 'OTHER',
    };
  }

  WardrobeStyle? _parseStyleFromApi(String value) {
    return switch (value.toUpperCase()) {
      'CASUAL' => WardrobeStyle.casual,
      'SMART_CASUAL' => WardrobeStyle.smartCasual,
      'FORMAL' => WardrobeStyle.formal,
      'STREETWEAR' => WardrobeStyle.streetwear,
      'SPORTY' => WardrobeStyle.sporty,
      'MINIMAL' => WardrobeStyle.minimal,
      'VINTAGE' => WardrobeStyle.vintage,
      'WORKWEAR' => WardrobeStyle.workwear,
      'PREPPY' => WardrobeStyle.preppy,
      'OTHER' => WardrobeStyle.other,
      _ => null,
    };
  }

  String _occasionToApi(WardrobeOccasion occasion) {
    return switch (occasion) {
      WardrobeOccasion.campus => 'CAMPUS',
      WardrobeOccasion.casual => 'CASUAL',
      WardrobeOccasion.work => 'WORK',
      WardrobeOccasion.dinner => 'DINNER',
      WardrobeOccasion.formalEvent => 'FORMAL_EVENT',
      WardrobeOccasion.party => 'PARTY',
      WardrobeOccasion.sport => 'SPORT',
      WardrobeOccasion.travel => 'TRAVEL',
      WardrobeOccasion.outdoor => 'OUTDOOR',
      WardrobeOccasion.daily => 'DAILY',
      WardrobeOccasion.other => 'OTHER',
    };
  }

  WardrobeOccasion? _parseOccasionFromApi(String value) {
    return switch (value.toUpperCase()) {
      'CAMPUS' => WardrobeOccasion.campus,
      'CASUAL' => WardrobeOccasion.casual,
      'WORK' => WardrobeOccasion.work,
      'DINNER' => WardrobeOccasion.dinner,
      'FORMAL_EVENT' => WardrobeOccasion.formalEvent,
      'PARTY' => WardrobeOccasion.party,
      'SPORT' => WardrobeOccasion.sport,
      'TRAVEL' => WardrobeOccasion.travel,
      'OUTDOOR' => WardrobeOccasion.outdoor,
      'DAILY' => WardrobeOccasion.daily,
      'OTHER' => WardrobeOccasion.other,
      _ => null,
    };
  }

  void _onDisplayNameChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _displayNameController.removeListener(_onDisplayNameChanged);
    _pageController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  List<Color> _getSelectedColors() {
    return _availableColors
        .where((c) => _selectedColorNames.contains(c.name))
        .map((c) => c.color)
        .toList();
  }

  void _nextPage() {
    HapticFeedback.lightImpact();
    if (_currentPage < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: AppMotion.expoOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _previousPage() {
    HapticFeedback.lightImpact();
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: AppMotion.expoOut,
      );
    }
  }

  Future<void> _finishOnboarding() async {
    HapticFeedback.mediumImpact();
    setState(() {
      _isSubmitting = true;
    });

    try {
      final displayName = _displayNameController.text.trim();
      final authRepo = ref.read(authRepositoryProvider);
      final tokens = await authRepo.getStoredTokens();
      final accessToken = tokens['access_token'];

      if (accessToken != null && displayName.isNotEmpty) {
        final remote = ref.read(authRemoteDataSourceProvider);
        await remote.updateProfile(
          accessToken: accessToken,
          displayName: displayName,
        );
        ref
            .read(authControllerProvider.notifier)
            .updateDisplayName(displayName);
      }

      await authRepo.updatePreferences(
        preferredStyles: _selectedStyles.map(_styleToApi).toList(),
        preferredColors: _selectedColorNames.toList(),
        occasions: _selectedOccasions.map(_occasionToApi).toList(),
      );

      await ref.read(authControllerProvider.notifier).completeOnboarding();
      ref.invalidate(wardrobeGapsProvider);
      ref.invalidate(outfitGeneratorProvider);
      ref.invalidate(savedOutfitsProvider);
      ref.invalidate(productCompatibilityProvider);
      ref.invalidate(recommendedProductsProvider);
      if (mounted) {
        if (context.canPop()) {
          context.pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Style preferences saved successfully'),
              backgroundColor: AppColors.charcoal,
            ),
          );
        } else {
          context.go('/home');
        }
      }
    } catch (e) {
      if (mounted) {
        final message = e is DioException
            ? (e.response?.data is Map &&
                      (e.response?.data as Map)['message'] != null
                  ? ((e.response!.data as Map)['message'] is List
                         ? ((e.response!.data as Map)['message'] as List).join(
                             '\n',
                           )
                         : (e.response!.data as Map)['message'].toString())
                  : 'Unable to complete onboarding. Please check your connection.')
            : 'Could not complete onboarding. Please try again.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stepLabels = [
      l10n?.phaseManifesto ?? 'Manifesto',
      l10n?.phaseAesthetic ?? 'Aesthetic',
      l10n?.phasePalette ?? 'Palette',
      l10n?.phaseContexts ?? 'Contexts',
      l10n?.phaseIdentity ?? 'Identity',
    ];

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.primaryCanvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: _currentPage > 0
            ? Padding(
                padding: const EdgeInsets.all(8.0),
                child: GlassIconButton(
                  icon: Icons.arrow_back,
                  tooltip: l10n?.backButton ?? 'Previous Step',
                  size: 38,
                  onPressed: _previousPage,
                ),
              )
            : (Navigator.of(context).canPop()
                ? Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GlassIconButton(
                      icon: Icons.close,
                      tooltip: 'Close',
                      size: 38,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  )
                : null),
        titleSpacing: 8,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l10n?.atelierEdition ?? 'WARDROBE SENSE',
            style: AppType.label(
              size: 11,
              color: AppColors.secondaryMutedText,
              weight: FontWeight.w700,
              tracking: 1.6,
            ),
          ),
        ),
        centerTitle: true,
        actions: [
          const LanguageSelectorButton(compact: true),
          if (_currentPage < 4)
            TextButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                _pageController.animateToPage(
                  4,
                  duration: const Duration(milliseconds: 350),
                  curve: AppMotion.expoOut,
                );
              },
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(
                l10n?.skipButton ?? 'Skip',
                style: AppType.body(
                  13.5,
                  color: AppColors.deepLuxuryAccent,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                // Segmented Progress Bar
                OnboardingStepperBar(
                  currentStep: _currentPage,
                  totalSteps: 5,
                  stepLabels: stepLabels,
                ),

                // Main Page View
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const BouncingScrollPhysics(),
                    onPageChanged: (page) {
                      setState(() {
                        _currentPage = page;
                      });
                    },
                    children: [
                      _buildWelcomePage(l10n),
                      _buildStylePage(l10n),
                      _buildColorPage(l10n),
                      _buildOccasionPage(l10n),
                      _buildProfilePage(l10n),
                    ],
                  ),
                ),

                // Bottom Call To Action Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: PrimaryButton(
                    label: _currentPage == 4
                        ? (Navigator.of(context).canPop()
                            ? (l10n != null
                                ? '${l10n.save} ${l10n.stylePreferencesTitle}'.toUpperCase()
                                : 'SAVE PREFERENCES')
                            : (l10n?.initializeWardrobe ?? 'INITIALIZE WARDROBE'))
                        : (l10n?.continueButton ?? 'CONTINUE'),
                    useMonoArrow: true,
                    isLoading: _isSubmitting,
                    onPressed: _nextPage,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 1: EDITORIAL WELCOME & CORE BENEFITS
  // ---------------------------------------------------------------------------
  Widget _buildWelcomePage(AppLocalizations? l10n) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.sageSurfaceTint,
              borderRadius: BorderRadius.circular(AppRadius.xs),
              border: Border.all(color: AppColors.hairlineDivider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.manifestoTitle ?? 'Understand what you own before you buy.',
                  style: AppType.display(
                    30,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n?.manifestoDescription ??
                      'Catalog the garments in your closet, build intentional daily outfits tailored to weather and occasion, and identify true wardrobe gaps before you shop.',
                  style: AppType.body(
                    14,
                    color: AppColors.secondaryMutedText,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildFeatureItem(
            Icons.inventory_2_outlined,
            l10n?.pillarWardrobeTitle ?? 'Digital Wardrobe',
            l10n?.pillarWardrobeDesc ??
                'Organize your pieces by material, cut, and weather suitability.',
          ),
          const SizedBox(height: 10),
          _buildFeatureItem(
            Icons.checkroom_outlined,
            l10n?.pillarStylistTitle ?? 'AI Personal Stylist',
            l10n?.pillarStylistDesc ??
                'Outfit suggestions grounded in the clothes you already own.',
          ),
          const SizedBox(height: 10),
          _buildFeatureItem(
            Icons.shopping_bag_outlined,
            l10n?.pillarShoppingTitle ?? 'Intentional Shopping',
            l10n?.pillarShoppingDesc ??
                'Spot missing staples and shop pieces that complement your rotation.',
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(
    IconData icon,
    String title,
    String description,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryCanvas,
              borderRadius: BorderRadius.circular(AppRadius.xs),
              border: Border.all(color: AppColors.hairlineDivider),
            ),
            child: Icon(icon, size: 20, color: AppColors.deepLuxuryAccent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppType.body(
                    14,
                    weight: FontWeight.w700,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: AppType.body(
                    12.5,
                    color: AppColors.secondaryMutedText,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 2: AESTHETIC ARCHETYPES
  // ---------------------------------------------------------------------------
  Widget _buildStylePage(AppLocalizations? l10n) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  l10n?.aestheticTitle ?? 'Your Aesthetic',
                  style: AppType.display(
                    30,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
              ),
              Text(
                '${_selectedStyles.length} of 4 selected',
                style: AppType.label(
                  size: 10.5,
                  weight: FontWeight.w600,
                  color: AppColors.sageInk,
                  tracking: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n?.aestheticSubtitle ??
                'Select 1 to 4 style archetypes that define your personal rotation. Your AI Stylist will anchor recommendations around these silhouettes.',
            style: AppType.body(
              13.5,
              color: AppColors.muted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),

          // Responsive 2-column Grid of Style Archetype Cards
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 12) / 2;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _availableStyles.map((item) {
                  final isSelected = _selectedStyles.contains(item.style);

                  return SizedBox(
                    width: cardWidth,
                    child: StyleArchetypeCard(
                      style: item.style,
                      title: item.title,
                      vibe: item.vibe,
                      description: item.description,
                      icon: item.icon,
                      isSelected: isSelected,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          if (isSelected) {
                            if (_selectedStyles.length > 1) {
                              _selectedStyles.remove(item.style);
                            }
                          } else {
                            if (_selectedStyles.length < 4) {
                              _selectedStyles.add(item.style);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Select up to 4 style archetypes.'),
                                  duration: Duration(milliseconds: 1500),
                                ),
                              );
                            }
                          }
                        });
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 3: COLOR SPECTRUM & HARMONY
  // ---------------------------------------------------------------------------
  Widget _buildColorPage(AppLocalizations? l10n) {
    final selectedColors = _getSelectedColors();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.paletteTitle ?? 'Color Palette',
            style: AppType.display(
              30,
              color: AppColors.primaryTypographyInk,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n?.paletteSubtitle ??
                'Choose the dominant tones that make up your wardrobe. We balance contrast and chromatic harmony in every daily outfit.',
            style: AppType.body(
              13.5,
              color: AppColors.muted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),

          // Live Dynamic Harmonizer Ribbon
          HarmonicPaletteBar(
            selectedColors: selectedColors,
            selectedColorNames: _selectedColorNames.toList(),
          ),
          const SizedBox(height: 18),

          // 2-column Grid of Luxury Swatch Cards
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 10) / 2;

              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _availableColors.map((colorItem) {
                  final isSelected = _selectedColorNames.contains(colorItem.name);

                  return SizedBox(
                    width: cardWidth,
                    child: ColorSwatchCard(
                      name: colorItem.name,
                      color: colorItem.color,
                      shadeDescription: colorItem.shadeDescription,
                      isSelected: isSelected,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          if (isSelected) {
                            if (_selectedColorNames.length > 1) {
                              _selectedColorNames.remove(colorItem.name);
                            }
                          } else {
                            _selectedColorNames.add(colorItem.name);
                          }
                        });
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 4: LIFE VECTORS & OCCASIONS
  // ---------------------------------------------------------------------------
  Widget _buildOccasionPage(AppLocalizations? l10n) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  l10n?.contextsTitle ?? 'Everyday Contexts',
                  style: AppType.display(
                    30,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
              ),
              Text(
                '${_selectedOccasions.length} selected',
                style: AppType.label(
                  size: 10.5,
                  weight: FontWeight.w600,
                  color: AppColors.sageInk,
                  tracking: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n?.contextsSubtitle ??
                'What environments do you dress for most frequently? Wardrobe Sense adapts outfits to weather, formality, and mobility.',
            style: AppType.body(
              13.5,
              color: AppColors.muted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),

          // Vertical Stack of Occasion Cards
          Column(
            children: _availableOccasions.map((item) {
              final isSelected = _selectedOccasions.contains(item.occasion);

              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: OccasionContextCard(
                  occasion: item.occasion,
                  title: item.title,
                  contextVibe: item.contextVibe,
                  description: item.description,
                  icon: item.icon,
                  isSelected: isSelected,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      if (isSelected) {
                        if (_selectedOccasions.length > 1) {
                          _selectedOccasions.remove(item.occasion);
                        }
                      } else {
                        _selectedOccasions.add(item.occasion);
                      }
                    });
                  },
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 5: CURATOR IDENTITY & 3D PASS CLIMAX
  // ---------------------------------------------------------------------------
  Widget _buildProfilePage(AppLocalizations? l10n) {
    final selectedColors = _getSelectedColors();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        12 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.identityTitle ?? 'Claim Your Archive',
            style: AppType.display(
              30,
              color: AppColors.primaryTypographyInk,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n?.identitySubtitle ??
                'Add a display name and review your style profile before entering your wardrobe.',
            style: AppType.body(
              13.5,
              color: AppColors.secondaryMutedText,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),

          // Live Editorial Style Profile Summary Card
          CuratorIdCard(
            displayName: _displayNameController.text,
            selectedStyles: _selectedStyles.toList(),
            selectedColors: selectedColors,
            selectedOccasions: _selectedOccasions.toList(),
          ),
          const SizedBox(height: 20),

          // Display Name Text Field
          AppTextField(
            label: l10n?.curatorDisplayName ?? 'Curator Display Name',
            hint: l10n?.displayNameHint ?? 'e.g., Andreas or Cristian',
            controller: _displayNameController,
            prefixIcon: Icons.badge_outlined,
          ),
          const SizedBox(height: 20),

          // Summary Specification Surface
          Container(
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(AppRadius.xs),
              border: Border.all(color: AppColors.hairlineDivider),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PROFILE SUMMARY',
                  style: AppType.label(
                    size: 10,
                    weight: FontWeight.w700,
                    tracking: 1.5,
                    color: AppColors.sageInk,
                  ),
                ),
                const SizedBox(height: 16),
                _buildSummaryRow(
                  'Archetypes',
                  _selectedStyles
                      .map((s) => _formatEnumName(s.name))
                      .join(', '),
                ),
                const Divider(height: 24, color: AppColors.hairline),
                _buildSummaryRow('Palette', _selectedColorNames.join(', ')),
                const Divider(height: 24, color: AppColors.hairline),
                _buildSummaryRow(
                  'Contexts',
                  _selectedOccasions
                      .map((o) => _formatEnumName(o.name))
                      .join(', '),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 85,
          child: Text(
            label,
            style: AppType.body(
              12.5,
              weight: FontWeight.w600,
              color: AppColors.boneDim,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppType.body(
              12.5,
              color: AppColors.muted,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  String _formatEnumName(String name) {
    final result = name.replaceAllMapped(
      RegExp(r'([A-Z])'),
      (match) => ' ${match.group(0)}',
    );
    return result[0].toUpperCase() + result.substring(1);
  }
}
