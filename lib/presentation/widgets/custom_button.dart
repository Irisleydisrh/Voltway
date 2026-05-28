import 'package:flutter/material.dart';

enum ButtonType {
  primary,
  secondary,
  outline,
  text
}

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final ButtonType type;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;
  final double? width;
  final double height;
  final double borderRadius;
  final EdgeInsets padding;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.type = ButtonType.primary,
    this.isLoading = false,
    this.isFullWidth = false,
    this.icon,
    this.width,
    this.height = 44.0,
    this.borderRadius = 8.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    Color backgroundColor = Colors.white;
    Color textColor = theme.primaryColor;
    Color borderColor = theme.primaryColor;
    
    switch (type) {
      case ButtonType.primary:
        backgroundColor = Colors.white;
        textColor = theme.primaryColor;
        borderColor = theme.primaryColor;
        break;
      case ButtonType.secondary:
        backgroundColor = Colors.white;
        textColor = theme.colorScheme.secondary;
        borderColor = theme.colorScheme.secondary;
        break;
      case ButtonType.outline:
        backgroundColor = Colors.white;
        textColor = theme.primaryColor;
        borderColor = theme.primaryColor;
        break;
      case ButtonType.text:
        backgroundColor = Colors.white;
        textColor = theme.primaryColor;
        borderColor = Colors.transparent;
        break;
    }

    Widget buttonChild = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          )
        else ...[
          if (icon != null) ...[
            Icon(icon, color: textColor, size: 20),
            const SizedBox(width: 8),
          ],
          Text(
            text,
            style: theme.textTheme.labelMedium?.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ],
    );

    return SizedBox(
      width: isFullWidth ? double.infinity : width,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          padding: padding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            side: BorderSide(color: borderColor),
          ),
          elevation: type == ButtonType.text ? 0 : 2,
        ),
        child: buttonChild,
      ),
    );
  }
} 
