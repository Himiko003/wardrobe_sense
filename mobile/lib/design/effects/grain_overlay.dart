import 'package:flutter/widgets.dart';

/// Legacy paper-grain overlay preserved as a static zero-cost slot so ambient
/// frame tickers never consume GPU cycles on editorial canvases.
class GrainOverlay extends StatelessWidget {
  const GrainOverlay({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
