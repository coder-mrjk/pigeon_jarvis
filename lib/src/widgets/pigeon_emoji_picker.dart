import 'package:flutter/material.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import '../theme/pigeon_colors.dart';

class PigeonEmojiPicker extends StatelessWidget {
  final TextEditingController textEditingController;

  const PigeonEmojiPicker({
    super.key,
    required this.textEditingController,
  });

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final bgColor = dark ? PigeonColors.darkBgBase : PigeonColors.lightBgBase;
    final iconColor = PigeonColors.textSecondary(context);
    
    return Container(
      height: 250,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(top: BorderSide(color: PigeonColors.glassBorder(context))),
      ),
      child: EmojiPicker(
        textEditingController: textEditingController,
        config: Config(
          height: 250,
          checkPlatformCompatibility: true,
          emojiViewConfig: EmojiViewConfig(
            backgroundColor: bgColor,
            columns: 7,
            emojiSizeMax: 28,
          ),
          bottomActionBarConfig: BottomActionBarConfig(
            backgroundColor: bgColor,
            buttonColor: bgColor,
            buttonIconColor: iconColor,
          ),
          searchViewConfig: SearchViewConfig(
            backgroundColor: bgColor,
          ),
          categoryViewConfig: CategoryViewConfig(
            backgroundColor: bgColor,
            indicatorColor: PigeonColors.primaryBlue(context),
            iconColorSelected: PigeonColors.primaryBlue(context),
            iconColor: iconColor,
          ),
        ),
      ),
    );
  }
}
