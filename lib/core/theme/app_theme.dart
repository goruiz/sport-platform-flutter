import 'package:flutter/material.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_system_ui.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';

/// Los dos temas de la app, claro y oscuro, que `MaterialApp` alterna según la preferencia del usuario. Los dos se arman
/// con el mismo código a partir de su [AppPalette]: lo único que cambia entre ellos son los colores. Define el aspecto por
/// defecto de cada componente de Material para que botones, campos, diálogos y hojas se vean igual en todas las pantallas
/// sin repetir estilos.
class AppTheme {
  static final ThemeData light = _build(AppPalette.light, Brightness.light);
  static final ThemeData dark = _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      fontFamily: AppFonts.body,
      colorScheme: _colorScheme(palette, brightness),
      scaffoldBackgroundColor: palette.bg,
      extensions: [palette],
      textTheme: _textTheme(palette),
      appBarTheme: _appBarTheme(palette, brightness),
      navigationBarTheme: _navigationBarTheme(palette),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: palette.action),
      filledButtonTheme: FilledButtonThemeData(style: _filledButtonStyle(palette)),
      elevatedButtonTheme: ElevatedButtonThemeData(style: _filledButtonStyle(palette)),
      outlinedButtonTheme: OutlinedButtonThemeData(style: _outlinedButtonStyle(palette)),
      textButtonTheme: TextButtonThemeData(style: _textButtonStyle(palette)),
      inputDecorationTheme: _inputDecorationTheme(palette),
      chipTheme: _chipTheme(palette),
      segmentedButtonTheme: _segmentedButtonTheme(palette),
      tabBarTheme: _tabBarTheme(palette),
      dialogTheme: _dialogTheme(palette),
      bottomSheetTheme: _bottomSheetTheme(palette),
      dividerTheme: DividerThemeData(color: palette.line, thickness: 1, space: 1),
      listTileTheme: ListTileThemeData(iconColor: palette.ink2, textColor: palette.ink),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.action,
        selectionColor: palette.actionSoft,
        selectionHandleColor: palette.action,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.surface,
        surfaceTintColor: Colors.transparent,
        textStyle: AppTextStyles.body.copyWith(color: palette.ink),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: palette.line),
        ),
      ),
    );
  }

  static ColorScheme _colorScheme(AppPalette palette, Brightness brightness) {
    return ColorScheme.fromSeed(seedColor: palette.action, brightness: brightness).copyWith(
      primary: palette.action,
      onPrimary: palette.onAction,
      primaryContainer: palette.actionSoft,
      onPrimaryContainer: palette.actionInk,
      secondary: palette.action,
      onSecondary: palette.onAction,
      secondaryContainer: palette.actionSoft,
      onSecondaryContainer: palette.actionInk,
      surface: palette.surface,
      onSurface: palette.ink,
      onSurfaceVariant: palette.ink2,
      surfaceContainerLowest: palette.bg,
      surfaceContainerLow: palette.bg,
      surfaceContainer: palette.surface,
      surfaceContainerHigh: palette.surface,
      surfaceContainerHighest: palette.surface2,
      outline: palette.line2,
      outlineVariant: palette.line,
      error: palette.live,
      onError: palette.onFill,
      errorContainer: palette.liveSoft,
      onErrorContainer: palette.liveInk,
      scrim: palette.overlay,
    );
  }

  /// Los roles de texto de Material (lo que usa un widget que no pide un estilo): títulos en Bricolage, el resto en Inter,
  /// todos con el color principal del tema y sin bajar de 12 px.
  static TextTheme _textTheme(AppPalette palette) {
    TextStyle title(double size) => AppTextStyles.sectionTitle.copyWith(
          fontSize: size,
          color: palette.ink,
          fontVariations: [FontVariation.opticalSize(size)],
        );
    TextStyle text(double size, FontWeight weight) =>
        AppTextStyles.body.copyWith(fontSize: size, fontWeight: weight, color: palette.ink);

    return TextTheme(
      displayLarge: title(57),
      displayMedium: title(45),
      displaySmall: title(36),
      headlineLarge: title(32),
      headlineMedium: title(28),
      headlineSmall: title(24),
      titleLarge: title(22),
      titleMedium: text(16, FontWeight.w600),
      titleSmall: text(14, FontWeight.w600),
      bodyLarge: text(16, FontWeight.w400),
      bodyMedium: text(14, FontWeight.w400),
      bodySmall: text(12, FontWeight.w400),
      labelLarge: text(14, FontWeight.w600),
      labelMedium: text(12, FontWeight.w600),
      labelSmall: text(12, FontWeight.w600),
    );
  }

  /// La barra de una pantalla secundaria: del color del fondo, para que el título y el contenido respiren juntos.
  static AppBarTheme _appBarTheme(AppPalette palette, Brightness brightness) => AppBarTheme(
        backgroundColor: palette.bg,
        foregroundColor: palette.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: AppSystemUi.forBrightness(brightness, palette),
        titleTextStyle: AppTextStyles.sectionTitle.copyWith(color: palette.ink),
        iconTheme: IconThemeData(color: palette.ink),
        actionsIconTheme: IconThemeData(color: palette.ink),
      );

  /// La barra inferior: el destino activo se marca con una «píldora» y todos llevan su nombre.
  static NavigationBarThemeData _navigationBarTheme(AppPalette palette) => NavigationBarThemeData(
        backgroundColor: palette.surface,
        indicatorColor: palette.actionSoft,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? palette.actionInk : palette.ink3,
            size: 24,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => AppTextStyles.footnote.copyWith(
            fontWeight: FontWeight.w600,
            color: states.contains(WidgetState.selected) ? palette.ink : palette.ink3,
          ),
        ),
      );

  static ButtonStyle _filledButtonStyle(AppPalette palette) => ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(64, AppSizes.touchTarget)),
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? palette.sunken : palette.action,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? palette.ink3 : palette.onAction,
        ),
        textStyle: const WidgetStatePropertyAll(AppTextStyles.cardTitle),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
      );

  static ButtonStyle _outlinedButtonStyle(AppPalette palette) => ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(64, AppSizes.touchTarget)),
        foregroundColor: WidgetStatePropertyAll(palette.ink),
        side: WidgetStatePropertyAll(BorderSide(color: palette.line2)),
        textStyle: const WidgetStatePropertyAll(AppTextStyles.cardTitle),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
      );

  static ButtonStyle _textButtonStyle(AppPalette palette) => ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(64, 44)),
        foregroundColor: WidgetStatePropertyAll(palette.actionInk),
        textStyle: WidgetStatePropertyAll(AppTextStyles.secondary.copyWith(fontWeight: FontWeight.w600)),
      );

  static InputDecorationTheme _inputDecorationTheme(AppPalette palette) => InputDecorationTheme(
        filled: true,
        fillColor: palette.surface2,
        hintStyle: AppTextStyles.bodyLarge.copyWith(color: palette.ink3),
        labelStyle: AppTextStyles.bodyLarge.copyWith(color: palette.ink2),
        errorStyle: AppTextStyles.caption.copyWith(color: palette.liveInk),
        prefixIconColor: palette.ink3,
        suffixIconColor: palette.ink3,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 14),
        border: _inputBorder(palette.line2),
        enabledBorder: _inputBorder(palette.line2),
        focusedBorder: _inputBorder(palette.action, width: 1.5),
        errorBorder: _inputBorder(palette.live),
        focusedErrorBorder: _inputBorder(palette.live, width: 1.5),
      );

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );

  /// Las «fichas» de filtro: la elegida se rellena de verde suave, con su borde y su texto de acción.
  static ChipThemeData _chipTheme(AppPalette palette) => ChipThemeData(
        backgroundColor: palette.surface,
        selectedColor: palette.actionSoft,
        showCheckmark: false,
        // El color (y solo el color) es el que cambia con el estado: el chip resuelve `labelStyle.color` y descarta un
        // `WidgetStateTextStyle` entero, con lo que el texto perdía su fuente y su tamaño.
        labelStyle: AppTextStyles.secondary.copyWith(
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected) ? palette.actionInk : palette.ink2,
          ),
        ),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(color: states.contains(WidgetState.selected) ? palette.action : palette.line2),
        ),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.tight, vertical: AppSpacing.tight),
      );

  static SegmentedButtonThemeData _segmentedButtonTheme(AppPalette palette) => SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? palette.actionSoft : palette.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? palette.actionInk : palette.ink2,
          ),
          side: WidgetStatePropertyAll(BorderSide(color: palette.line2)),
          textStyle: WidgetStatePropertyAll(AppTextStyles.secondary.copyWith(fontWeight: FontWeight.w600)),
        ),
      );

  static TabBarThemeData _tabBarTheme(AppPalette palette) => TabBarThemeData(
        labelColor: palette.ink,
        unselectedLabelColor: palette.ink3,
        indicatorColor: palette.action,
        dividerColor: palette.line,
        labelStyle: AppTextStyles.cardTitle.copyWith(fontSize: 14),
        unselectedLabelStyle: AppTextStyles.cardTitle.copyWith(fontSize: 14),
      );

  static DialogThemeData _dialogTheme(AppPalette palette) => DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        barrierColor: palette.overlay,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        titleTextStyle: AppTextStyles.sectionTitle.copyWith(color: palette.ink),
        contentTextStyle: AppTextStyles.body.copyWith(color: palette.ink2, height: 1.4),
      );

  static BottomSheetThemeData _bottomSheetTheme(AppPalette palette) => BottomSheetThemeData(
        backgroundColor: palette.surface,
        modalBackgroundColor: palette.surface,
        modalBarrierColor: palette.overlay,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        ),
      );
}
