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

      await ref.read(authControllerProvider.notifier).completeOnboarding();
      if (mounted) {
        if (context.canPop()) {
          context.pop();
          final l10n = AppLocalizations.of(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                l10n != null
                    ? '${l10n.stylePreferencesTitle} ${l10n.save.toLowerCase()}'
                    : 'Style preferences updated',
              ),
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
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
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
        title: Text(
          l10n?.atelierEdition ?? 'WS // ATELIER',
          style: AppType.label(
            size: 11,
            color: AppColors.muted,
            weight: FontWeight.w700,
            tracking: 2.2,
          ),
        ),
        centerTitle: true,
        actions: [
          const LanguageSelectorButton(compact: true),
          const SizedBox(width: 4),
          if (_currentPage < 4)
            TextButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                _pageController.animateToPage(
                  4,
                  duration: const Duration(milliseconds: 450),
                  curve: AppMotion.expoOut,
                );
              },
              child: Text(
                l10n?.skipButton ?? 'Skip',
                style: AppType.body(
                  13.5,
                  color: AppColors.boneDim,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // Dynamic Atmospheric Aurora
          const Positioned.fill(
            child: AuroraBackground(
              opacity: 0.55,
            ),
          ),
          SafeArea(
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
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 1: WELCOME & 3D INTERACTIVE MANIFESTO
  // ---------------------------------------------------------------------------
  Widget _buildWelcomePage(AppLocalizations? l10n) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Interactive 3D Exploded Layer Stack
          Reveal(
            child: _build3DHeroStack(),
          ),
          const SizedBox(height: 18),

          Reveal(
            delay: const Duration(milliseconds: 100),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.raised,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.hairline),
              ),
              child: Text(
                'PHILOSOPHY // 01',
                style: AppType.label(
                  size: 9.5,
                  weight: FontWeight.w700,
                  tracking: 2.0,
                  color: AppColors.acid,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          Reveal(
            delay: const Duration(milliseconds: 150),
            child: Text(
              l10n?.manifestoTitle ?? 'Understand what you own before you buy.',
              style: AppType.display(
                32,
                color: AppColors.bone,
              ),
            ),
          ),
          const SizedBox(height: 12),

          Reveal(
            delay: const Duration(milliseconds: 200),
            child: Text(
              l10n?.manifestoDescription ??
                  'Wardrobe Sense transforms your clothing collection into an intelligent neural graph. Before acquiring another piece, discover what harmonizes with your wardrobe and identify true gaps.',
              style: AppType.body(
                14,
                color: AppColors.muted,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Interactive Three Pillars
          Reveal(
            delay: const Duration(milliseconds: 250),
            child: _buildPillarItem(
              Icons.inventory_2_outlined,
              l10n?.pillarWardrobeTitle ?? '01. DIGITAL WARDROBE',
              l10n?.pillarWardrobeDesc ??
                  'Archive by fiber, drape, cut and climate suitability.',
            ),
          ),
          const SizedBox(height: 10),
          Reveal(
            delay: const Duration(milliseconds: 300),
            child: _buildPillarItem(
              Icons.auto_awesome_outlined,
              l10n?.pillarStylistTitle ?? '02. AI PERSONAL STYLIST',
              l10n?.pillarStylistDesc ??
                  'Context-aware outfit recommendations calibrated to your calendar & weather.',
            ),
          ),
          const SizedBox(height: 10),
          Reveal(
            delay: const Duration(milliseconds: 350),
            child: _buildPillarItem(
              Icons.shopping_bag_outlined,
              l10n?.pillarShoppingTitle ?? '03. INTENTIONAL SHOPPING',
              l10n?.pillarShoppingDesc ??
                  'Identify wardrobe gaps and acquire pieces that complete your existing rotation.',
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _build3DHeroStack() {
    return ExplodedStack(
      height: 200,
      spread: 1.15,
      layers: [
        // Layer 1 (Deep): Architectural Proportion
        ExplodedLayer(
          depth: -0.6,
          width: 250,
          height: 100,
          alignment: Alignment.center,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.raised.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.hairlineStrong),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(
                  Icons.straighten_outlined,
                  size: 20,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '01 // PROPORTION & DRAPE',
                    style: AppType.label(
                      size: 9.5,
                      weight: FontWeight.w700,
                      color: AppColors.muted,
                      tracking: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Layer 2 (Mid): Texture & Weave
        ExplodedLayer(
          depth: 0.0,
          width: 280,
          height: 110,
          alignment: Alignment.center,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.hairline),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(
                  Icons.texture_rounded,
                  size: 20,
                  color: AppColors.boneDim,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '02 // TEXTURE & CHROMA',
                    style: AppType.label(
                      size: 9.5,
                      weight: FontWeight.w700,
                      color: AppColors.boneDim,
                      tracking: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Layer 3 (Fore): Chrome Orb Stylist Core
        ExplodedLayer(
          depth: 0.8,
          width: 110,
          height: 110,
          alignment: Alignment.center,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.acid.withValues(alpha: 0.22),
                    blurRadius: 28,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const ChromeOrb(size: 78),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPillarItem(
    IconData icon,
    String title,
    String description,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.hairlineStrong),
        boxShadow: [
          BoxShadow(
            color: AppColors.charcoal.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.paperRaised,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.hairlineStrong),
            ),
            child: Icon(icon, size: 20, color: AppColors.mutedOlive),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppType.body(
                    13.5,
                    weight: FontWeight.w700,
                    color: AppColors.softBlack,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: AppType.body(
                    12.5,
                    color: AppColors.inkSecondary,
                    height: 1.35,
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
            children: [
              Text(
                'AESTHETIC CODEX',
                style: AppType.label(
                  size: 10,
                  weight: FontWeight.w700,
                  color: AppColors.acid,
                  tracking: 2.0,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.raised,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.hairline),
                ),
                child: Text(
                  '${_selectedStyles.length} ACTIVE',
                  style: AppType.label(
                    size: 9.5,
                    weight: FontWeight.w700,
                    color: AppColors.boneDim,
                    tracking: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n?.aestheticTitle ?? 'Your Aesthetic',
            style: AppType.display(
              32,
              color: AppColors.bone,
            ),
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
            'CHROMATIC MATRIX',
            style: AppType.label(
              size: 10,
              weight: FontWeight.w700,
              color: AppColors.acid,
              tracking: 2.0,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n?.paletteTitle ?? 'Color Palette',
            style: AppType.display(
              32,
              color: AppColors.bone,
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
            children: [
              Text(
                'LIFE VECTORS',
                style: AppType.label(
                  size: 10,
                  weight: FontWeight.w700,
                  color: AppColors.acid,
                  tracking: 2.0,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.raised,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.hairline),
                ),
                child: Text(
                  '${_selectedOccasions.length} SELECTED',
                  style: AppType.label(
                    size: 9.5,
                    weight: FontWeight.w700,
                    color: AppColors.boneDim,
                    tracking: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n?.contextsTitle ?? 'Everyday Contexts',
            style: AppType.display(
              32,
              color: AppColors.bone,
            ),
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'IDENTITY ARCHIVE',
            style: AppType.label(
              size: 10,
              weight: FontWeight.w700,
              color: AppColors.acid,
              tracking: 2.0,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n?.identityTitle ?? 'Claim Your Archive',
            style: AppType.display(
              32,
              color: AppColors.bone,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n?.identitySubtitle ??
                'Your personal Wardrobe Sense Curator Pass is ready for initialization. Touch and drag the pass to inspect it in 3D.',
            style: AppType.body(
              13.5,
              color: AppColors.muted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),

          // 3D Perspective Curator Pass
          CuratorIdCard(
            displayName: _displayNameController.text,
            selectedStyles: _selectedStyles.toList(),
            selectedColors: selectedColors,
            selectedOccasions: _selectedOccasions.toList(),
          ),
          const SizedBox(height: 24),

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
              color: AppColors.pureWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.hairlineStrong),
              boxShadow: [
                BoxShadow(
                  color: AppColors.charcoal.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'PREFERENCE BLUEPRINT',
                      style: AppType.label(
                        size: 9.5,
                        weight: FontWeight.w700,
                        tracking: 2.0,
                        color: AppColors.mutedOlive,
                      ),
                    ),
                    const Icon(
                      Icons.verified_outlined,
                      size: 16,
                      color: AppColors.mutedOlive,
                    ),
                  ],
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
