  import 'package:flutter/material.dart';
  import 'package:google_fonts/google_fonts.dart';
  import 'package:culina_app/screens/tabs.dart';

  class WelcomeScreen extends StatefulWidget {
    const WelcomeScreen({super.key});

    @override
    State<WelcomeScreen> createState() => _WelcomeScreenState();
  }

  class _WelcomeScreenState extends State<WelcomeScreen> {
    @override
    void initState() {
      super.initState();

      Future.delayed(const Duration(seconds: 4), () {
        if (!mounted) return;

        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const TabsScreen()));
      });
    }

    @override
    Widget build(BuildContext context) {
      //final textColor = Theme.of(context).colorScheme.secondary;

      return Scaffold(
        body: Stack(
          children: [
            SizedBox.expand(
              child: Image.asset('lib/images/background.jpg', fit: BoxFit.cover),
            ),

            Container(
              color: Colors.white.withValues(
                alpha: 0.85,
              ), //samo da bi slika bila providna, mozda  mogu i sliku direktno
            ),

            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Culina',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 42,
                        fontWeight: FontWeight.w700,
                        color:  const Color(0xFF283618),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Izaberi. Pripremi. Posluži.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation(Color(0xFF283618)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
  }
