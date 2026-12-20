import 'package:flutter/widgets.dart';

/// Complete visual style supplied to a host or an individual step.
class GameTutorialTheme {
  /// Optional image, icon or widget. Its center tracks the contact position.
  final Widget? pointer;
  final double pointerSize;

  /// Rotation in radians about the contact position.
  final double pointerRotation;
  final double pointerOpacity;
  final Color pointerColor;
  final TextStyle? titleStyle;
  final TextStyle? bodyStyle;
  final TextStyle? buttonStyle;
  final double buttonRadius;
  final List<BoxShadow> shadows;
  final double glowRadius;

  /// Width cap for both built-in and custom instructions, in logical pixels.
  final double tooltipMaxWidth;

  const GameTutorialTheme({
    this.pointer,
    this.pointerSize = 64,
    this.pointerRotation = -0.3,
    this.pointerOpacity = 1,
    this.pointerColor = const Color(0xfffff9e8),
    this.titleStyle,
    this.bodyStyle,
    this.buttonStyle,
    this.buttonRadius = 14,
    this.shadows = const [
      BoxShadow(color: Color(0x44000000), blurRadius: 18, offset: Offset(0, 6)),
    ],
    this.glowRadius = 6,
    this.tooltipMaxWidth = 380,

    this.primaryColor = const Color(0xFFFFB800),
    this.accentColor = const Color(0xFF4CC9F0),
    this.backgroundColor = const Color(0xFF171A21),
    this.tooltipColor = const Color(0xFFF8FAFC),
    this.tooltipTextColor = const Color(0xFF171A21),
    this.borderColor = const Color(0xFFFFD166),
    this.borderWidth = 3,
    this.glowColor = const Color(0x66FFB800),
    this.cornerRadius = 20,
    this.tooltipPadding = const EdgeInsets.all(18),
  }) : assert(pointerOpacity >= 0 && pointerOpacity <= 1),
       assert(pointerSize > 0),
       assert(tooltipMaxWidth > 0),
       assert(borderWidth >= 0),
       assert(glowRadius >= 0),
       assert(buttonRadius >= 0),
       assert(cornerRadius >= 0);

  final Color primaryColor;
  final Color accentColor;
  final Color backgroundColor;
  final Color tooltipColor;
  final Color tooltipTextColor;
  final Color borderColor;
  final Color glowColor;
  final double borderWidth;
  final double cornerRadius;
  final EdgeInsets tooltipPadding;

  static const classic = GameTutorialTheme();
  static const dark = GameTutorialTheme(
    primaryColor: Color(0xFF8B5CF6),
    accentColor: Color(0xFF22D3EE),
    backgroundColor: Color(0xFF080B12),
    tooltipColor: Color(0xFF171C28),
    tooltipTextColor: Color(0xFFF8FAFC),
  );
  static const neon = GameTutorialTheme(
    primaryColor: Color(0xFFFF2BD6),
    accentColor: Color(0xFF00F5D4),
    backgroundColor: Color(0xFF090014),
    tooltipColor: Color(0xFF1A1033),
    tooltipTextColor: Color(0xFFFDF4FF),
    borderColor: Color(0xFF00F5D4),
  );
  static const minimal = GameTutorialTheme(
    primaryColor: Color(0xFF111827),
    accentColor: Color(0xFF2563EB),
    tooltipColor: Color(0xFFFFFFFF),
    tooltipTextColor: Color(0xFF111827),
    borderColor: Color(0xFF2563EB),
    cornerRadius: 12,
  );
}
