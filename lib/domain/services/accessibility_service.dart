import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


class AccessibilityService {
  static final AccessibilityService _instance = AccessibilityService._internal();
  factory AccessibilityService() => _instance;
  AccessibilityService._internal();

  // Configuración de accesibilidad
  static const double minTextSize = 14.0;
  static const double minButtonTextSize = 12.0;
  static const double minTouchTargetSize = 48.0;
  static const double minContrastRatio = 4.5;

  // Fuentes accesibles
  static const String primaryFont = 'Roboto';
  static const String secondaryFont = 'SF Pro';

  // Colores accesibles
  static const Color primaryTextColor = Color(0xFF000000);
  static const Color secondaryTextColor = Color(0xFF666666);
  static const Color backgroundColor = Color(0xFFFFFFFF);
  static const Color errorColor = Color(0xFFD32F2F);
  static const Color successColor = Color(0xFF388E3C);

  // Configuración de texto
  TextStyle getBodyTextStyle(BuildContext context) {
    return TextStyle(
      fontFamily: primaryFont,
      fontSize: minTextSize.sp,
      color: primaryTextColor,
      height: 1.5,
    );
  }

  TextStyle getButtonTextStyle(BuildContext context) {
    return TextStyle(
      fontFamily: primaryFont,
      fontSize: minButtonTextSize.sp,
      color: backgroundColor,
      fontWeight: FontWeight.w500,
    );
  }

  // Configuración de botones
  ButtonStyle getAccessibleButtonStyle(BuildContext context) {
    return ElevatedButton.styleFrom(
      minimumSize: Size(minTouchTargetSize.w, minTouchTargetSize.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.r),
      ),
    );
  }

  // Configuración de campos de texto
  InputDecoration getAccessibleInputDecoration(BuildContext context, {
    required String label,
    String? hint,
    String? error,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: error,
      labelStyle: TextStyle(
        fontSize: minTextSize.sp,
        color: primaryTextColor,
      ),
      hintStyle: TextStyle(
        fontSize: minTextSize.sp,
        color: secondaryTextColor,
      ),
      errorStyle: TextStyle(
        fontSize: minTextSize.sp,
        color: errorColor,
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: 12.h,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
      ),
    );
  }

  // Método corregido: envuelve un widget con Semantics para accesibilidad
  Widget getSemanticsWrapper({
    required Widget child,
    required String label,
    String? hint,
    bool isButton = false,
    bool isTextField = false,
  }) {
    return Semantics(
      label: label,
      hint: hint,
      button: isButton,
      textField: isTextField,
      child: child,
    );
  }

  // Configuración de gestos
  GestureDetector getAccessibleGestureDetector({
    required Widget child,
    required VoidCallback onTap,
    String? semanticLabel,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Semantics(
        label: semanticLabel,
        button: true,
        child: child,
      ),
    );
  }

  // Configuración de feedback táctil
  void provideHapticFeedback() {
    HapticFeedback.mediumImpact();
  }

  // Configuración de contraste (puedes implementar el cálculo real)
  bool isContrastRatioAcceptable(Color foreground, Color background) {
    // TODO: implementar cálculo real de ratio de contraste según WCAG
    return true;
  }

  // Configuración de tamaño de texto
  double getScaledFontSize(double baseSize) {
    return baseSize.sp;
  }

  // Configuración de espaciado
  double getScaledSpacing(double baseSpacing) {
    return baseSpacing.w;
  }

  // Configuración de márgenes
  EdgeInsets getScaledMargins({
    double horizontal = 16,
    double vertical = 8,
  }) {
    return EdgeInsets.symmetric(
      horizontal: horizontal.w,
      vertical: vertical.h,
    );
  }

  // Configuración de padding
  EdgeInsets getScaledPadding({
    double horizontal = 16,
    double vertical = 8,
  }) {
    return EdgeInsets.symmetric(
      horizontal: horizontal.w,
      vertical: vertical.h,
    );
  }

  // TODO: Implement accessibility features
}
