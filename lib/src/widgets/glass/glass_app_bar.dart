import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/pigeon_colors.dart';

/// PIGEON™ — Glass App Bar per SKILL.md (Theme-Aware)
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBackButton;
  final VoidCallback? onBack;
  final double height;

  const GlassAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.leading,
    this.showBackButton = true,
    this.onBack,
    this.height = 56,
  });

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: dark
                ? PigeonColors.darkBgPage.withValues(alpha: 0.75)
                : PigeonColors.lightBgBase.withValues(alpha: 0.70),
            border: Border(
              bottom: BorderSide(
                color: PigeonColors.glassBorder(context),
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: height,
              child: Row(
                children: [
                  // Leading / Back button
                  if (leading != null)
                    leading!
                  else if (showBackButton)
                    IconButton(
                      onPressed: onBack ?? () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                        color: PigeonColors.textPrimary(context),
                      ),
                    ),

                  // Title
                  Expanded(
                    child: titleWidget ??
                        (title != null
                            ? Text(
                                title!,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: PigeonColors.textPrimary(context),
                                ),
                                overflow: TextOverflow.ellipsis,
                              )
                            : const SizedBox()),
                  ),

                  // Actions
                  if (actions != null) ...actions!,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
