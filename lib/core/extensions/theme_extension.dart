import 'package:flutter/material.dart';

extension ThemeExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get text => theme.textTheme;
  bool get isDark => theme.brightness == Brightness.dark;
  Color get primaryTextColor => text.bodyLarge?.color ?? Colors.black;
}

extension TextStyleExtensions on TextStyle {
  TextStyle get bold => copyWith(fontWeight: FontWeight.bold);
  TextStyle get w500 => copyWith(fontWeight: FontWeight.w500);
  TextStyle get w600 => copyWith(fontWeight: FontWeight.w600);
  TextStyle get w700 => copyWith(fontWeight: FontWeight.w700);
  
  TextStyle primary(BuildContext context) => copyWith(color: Theme.of(context).primaryColor);
  TextStyle op(double opacity) => copyWith(color: color?.withOpacity(opacity));
  TextStyle get underline => copyWith(decoration: TextDecoration.underline);
}
