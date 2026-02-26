import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:culina_app/screens/welcome.dart';

const kTextBrown = Color(0xFF4A3428);
const kTextBrownDark = Color.fromARGB(255, 238, 209, 174);

Color textBrown(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return isDark ? kTextBrownDark : kTextBrown;
}

final theme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    brightness: Brightness.light,
    seedColor: const Color.fromARGB(255, 61, 82, 36),
  ),
  textTheme: GoogleFonts.montserratTextTheme(),
  appBarTheme: AppBarTheme(
    titleTextStyle: GoogleFonts.montserrat(
      fontSize: 22,
      fontWeight: FontWeight.w500,
      color: const Color(0xFF283618),
    ),
  ),
);
final darkTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    brightness: Brightness.dark,
    seedColor: const Color(0xFF283618),
  ),
  textTheme: GoogleFonts.montserratTextTheme(),
  appBarTheme: AppBarTheme(
    titleTextStyle: GoogleFonts.montserrat(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: const Color.fromARGB(255, 252, 255, 252),
    ),
  ),
);

void main() {
  runApp(const ProviderScope(child: App())); //da bi riverpod radio
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      darkTheme: darkTheme,
      theme: theme,
      home: WelcomeScreen(),
    );
  }
}
