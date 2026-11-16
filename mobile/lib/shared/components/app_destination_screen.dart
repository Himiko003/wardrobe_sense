import 'package:flutter/material.dart';

import '../../design/design.dart';

class AppDestinationScreen extends StatelessWidget {
  const AppDestinationScreen({
    required this.title,
    required this.subtitle,
    required this.icon,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar.large(
            backgroundColor: AppColors.warmIvory,
            title: Text(
              title,
              style: AppType.display(
                32,
                color: AppColors.softBlack,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            sliver: SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.pureWhite,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.hairlineStrong),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.charcoal.withValues(alpha: 0.03),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.paperRaised,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.hairlineStrong),
                      ),
                      child: Icon(icon, size: 32, color: AppColors.mutedOlive),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      title,
                      style: AppType.display(
                        24,
                        color: AppColors.softBlack,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: AppType.body(
                        14,
                        color: AppColors.inkSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'FOUNDATION SCREEN',
                      style: AppType.label(
                        size: 10,
                        weight: FontWeight.w700,
                        tracking: 2.0,
                        color: AppColors.mutedOlive,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
