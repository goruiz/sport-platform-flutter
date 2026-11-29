import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/theme/crest_tone.dart';
import 'package:sport_platform/shared/widgets/initials_avatar.dart';
import 'package:sport_platform/shared/widgets/logo_image.dart';

/// El escudo de un equipo: un cuadrado redondeado con su logo o, si no tiene, sus iniciales sobre el color de su nombre
/// (el mismo equipo siempre tiene el mismo color). Las personas van en un círculo (`InitialsAvatar`).
class TeamCrest extends StatelessWidget {
  /// Las esquinas son esta parte del lado.
  static const double _cornerRatio = 0.32;
  static const double _initialsRatio = 0.36;
  static const double _initialsSpacingRatio = 0.02;

  final String name;
  final String? logoUrl;
  final double size;

  const TeamCrest({super.key, required this.name, this.logoUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    final tone = CrestTone.of(name, context.palette);
    final radius = BorderRadius.circular(size * _cornerRatio);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: tone.background, borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.center,
        child: LogoImage(url: logoUrl, size: size, fallback: _initials(tone)),
      ),
    );
  }

  Widget _initials(CrestTone tone) {
    final fontSize = size * _initialsRatio;
    return Text(
      InitialsAvatar.initialsOf(name),
      style: TextStyle(
        color: tone.foreground,
        fontFamily: AppFonts.display,
        fontSize: fontSize,
        height: 1,
        fontWeight: FontWeight.w800,
        letterSpacing: fontSize * _initialsSpacingRatio,
      ),
    );
  }
}
