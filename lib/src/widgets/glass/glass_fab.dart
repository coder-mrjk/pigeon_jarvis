import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/pigeon_colors.dart';
import '../create_bottom_sheet.dart';

class GlassFAB extends ConsumerWidget {
  const GlassFAB({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: PigeonColors.primaryGradient(context),
        boxShadow: [
          BoxShadow(
            color: PigeonColors.primaryBlue(context).withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: PigeonColors.accentPink(context).withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: FloatingActionButton(
        heroTag: 'global_create_fab', // ensures stable Hero animations across routes
        elevation: 0,
        backgroundColor: Colors.transparent,
        onPressed: () => CreateBottomSheet.show(context, ref),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}
