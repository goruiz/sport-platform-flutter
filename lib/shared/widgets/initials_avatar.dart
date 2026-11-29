import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/crest_tone.dart';
import 'package:sport_platform/shared/widgets/logo_image.dart';

/// Un círculo con la imagen de una persona (su foto) y, si no la hay, sus iniciales sobre un color que siempre es el mismo
/// para ese nombre. Los equipos usan `TeamCrest` (cuadrado redondeado); las personas, este círculo.
class InitialsAvatar extends StatelessWidget {
  final String name;
  final String? logoUrl;
  final double size;

  const InitialsAvatar({
    super.key,
    required this.name,
    this.logoUrl,
    this.size = 44,
  });

  /// Hasta dos iniciales: «Los Halcones» → «LH», «Tigres» → «TI». Un nombre vacío da «?».
  static String initialsOf(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      final word = words.first;
      return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  /// Un color vivo del matiz de [name]: el mismo nombre da siempre el mismo (ver `CrestTone`).
  static Color colorOf(String name) => HSLColor.fromAHSL(1, CrestTone.hueOf(name), 0.6, 0.35).toColor();

  @override
  Widget build(BuildContext context) {
    final tone = CrestTone.of(name, context.palette);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: tone.background),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: LogoImage(url: logoUrl, size: size, fallback: _initials(tone)),
    );
  }

  Widget _initials(CrestTone tone) => Text(
        initialsOf(name),
        style: TextStyle(
          color: tone.foreground,
          fontFamily: AppFonts.display,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      );
}
