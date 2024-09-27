import 'package:flutter/material.dart';
import 'theme_colors.dart';

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColorDark: kPrimaryColor,
    primaryColorLight: kPrimaryColor,
    primaryColor: kPrimaryColor,
    scaffoldBackgroundColor: white,
    fontFamily: 'Nunito',
    appBarTheme: AppBarTheme(
      color: kPrimaryColor,
      foregroundColor: white,
      elevation: 0,
      iconTheme: const IconThemeData(color: white),
      toolbarTextStyle: const TextTheme(
        titleLarge: TextStyle(
          color: white,
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
        ),
      ).titleLarge,
      titleTextStyle: const TextTheme(
        titleLarge: TextStyle(
          color: white,
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
        ),
      ).titleLarge,
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: 32.0,
        color: black,
        fontWeight: FontWeight.bold,
      ),
      displayMedium: TextStyle(
        fontSize: 24.0,
        color: black,
        fontWeight: FontWeight.bold,
      ),
      displaySmall: TextStyle(
        fontSize: 20.0,
        color: black,
        fontWeight: FontWeight.bold,
      ),
      titleMedium: TextStyle(
        fontSize: 16.0,
        color: black,
        fontWeight: FontWeight.bold,
      ),
      bodyLarge: TextStyle(
        fontSize: 16.0,
        color: black,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.0,
        color: black,
      ),
      labelMedium: TextStyle(
        fontSize: 14.0,
        color: black,
        fontWeight: FontWeight.bold,
      ),
      labelLarge: TextStyle(
        fontSize: 18.0,
        color: kPrimaryColor,
        fontWeight: FontWeight.bold,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: const BorderSide(color: grey),
      ),
      fillColor: grey,
      filled: true,
      labelStyle: const TextStyle(
        color: Colors.black, // Customize label color
        fontSize: 16.0, // Customize label font size
        fontWeight: FontWeight.bold, // Customize label font weight
      ),
      floatingLabelStyle: const TextStyle(
        color: kPrimaryColor, // Customize label color
        fontSize: 16.0, // Customize label font size
        fontWeight: FontWeight.bold, // Customize label font weight
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: const BorderSide(color: grey),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: const BorderSide(color: kPrimaryColor),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all<Color>(kPrimaryColor),
        minimumSize: MaterialStateProperty.all(const Size.fromHeight(50)),
        shape: MaterialStateProperty.all<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25.0),
          ),
        ),
        padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
          const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        ),
        textStyle: MaterialStateProperty.all<TextStyle>(
          const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: MaterialStateProperty.all(const Size.fromHeight(50)),
        shape: MaterialStateProperty.all<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25.0),
          ),
        ),
        padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
          const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        ),
        textStyle: MaterialStateProperty.all<TextStyle>(
          const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ),
    colorScheme: ThemeData.light().colorScheme.copyWith(
          primary: kPrimaryColor,
          secondary: kPrimaryColor,
          tertiary: kPrimaryColor,
        ),
  );

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColorDark: kPrimaryColor,
    primaryColorLight: kPrimaryColor,
    primaryColor: kPrimaryColor,
    scaffoldBackgroundColor: black,
    appBarTheme: AppBarTheme(
      color: kPrimaryColor,
      elevation: 0,
      iconTheme: const IconThemeData(color: white),
      toolbarTextStyle: const TextTheme(
        titleLarge: TextStyle(
          color: white,
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
        ),
      ).titleLarge,
      titleTextStyle: const TextTheme(
        titleLarge: TextStyle(
          color: white,
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
        ),
      ).titleLarge,
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: 32.0,
        color: white,
        fontWeight: FontWeight.bold,
      ),
      displayMedium: TextStyle(
        fontSize: 24.0,
        color: white,
        fontWeight: FontWeight.bold,
      ),
      displaySmall: TextStyle(
        fontSize: 20.0,
        color: white,
        fontWeight: FontWeight.bold,
      ),
      bodyLarge: TextStyle(
        fontSize: 16.0,
        color: white,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.0,
        color: white,
      ),
      labelLarge: TextStyle(
        fontSize: 18.0,
        color: kPrimaryColor,
        fontWeight: FontWeight.bold,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
      ),
      floatingLabelStyle: const TextStyle(
        color: kPrimaryColor, // Customize label color
        fontSize: 16.0, // Customize label font size
        fontWeight: FontWeight.bold, // Customize label font weight
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: const BorderSide(color: kPrimaryColor),
      ),
      labelStyle: const TextStyle(
        color: Colors.grey, // Customize label color
        fontSize: 16.0, // Customize label font size
        fontWeight: FontWeight.bold, // Customize label font weight
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all<Color>(kPrimaryColor),
        shape: MaterialStateProperty.all<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
        padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
          const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        ),
        textStyle: MaterialStateProperty.all<TextStyle>(
          const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ),
    colorScheme: ThemeData.dark().colorScheme.copyWith(
          primary: kPrimaryColor,
          secondary: kPrimaryColor,
          tertiary: kPrimaryColor,
        ),
  );
}

extension ThemeExtension on BuildContext {
  TextTheme get textTheme => Theme.of(this).textTheme;

  TextStyle get displayLarge => textTheme.displayLarge ?? const TextStyle();
  TextStyle get displayMedium => textTheme.displayMedium ?? const TextStyle();
  TextStyle get displaySmall => textTheme.displaySmall ?? const TextStyle();
  TextStyle get headlineMedium => textTheme.headlineMedium ?? const TextStyle();
  TextStyle get headlineSmall => textTheme.headlineSmall ?? const TextStyle();
  TextStyle get titleLarge => textTheme.titleLarge ?? const TextStyle();
  TextStyle get titleMedium => textTheme.titleMedium ?? const TextStyle();
  TextStyle get titleSmall => textTheme.titleSmall ?? const TextStyle();
  TextStyle get bodyLarge => textTheme.bodyLarge ?? const TextStyle();
  TextStyle get bodyMedium => textTheme.bodyMedium ?? const TextStyle();
  TextStyle get bodySmall => textTheme.bodySmall ?? const TextStyle();
  TextStyle get labelLarge => textTheme.labelLarge ?? const TextStyle();
  TextStyle get labelSmall => textTheme.labelSmall ?? const TextStyle();
}
