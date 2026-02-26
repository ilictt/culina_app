import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key, required this.onSelectScreen});

  final void Function(String identifier) onSelectScreen;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Culina',
                    style: GoogleFonts.montserrat(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF283618),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Izaberi. Pripremi. Posluži.',
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: Color.fromARGB(96, 40, 54, 24)),

            const SizedBox(height: 12),

            _DrawerItem(
              icon: Icons.restaurant_menu_rounded,
              title: 'Recepti',
              onTap: () => onSelectScreen('meals'),
            ),

            _DrawerItem(
              icon: Icons.tune_rounded,
              title: 'Filteri',
              onTap: () => onSelectScreen('filters'),
            ),

            _DrawerItem(
              icon: Icons.calendar_month_rounded,
              title: 'Plan obroka',
              onTap: () => onSelectScreen('meal-planner'),
            ),

            _DrawerItem(
              icon: Icons.add_circle_outline_rounded,
              title: 'Dodaj recept',
              onTap: () => onSelectScreen('new-meal'),
            ),

            // const Spacer(), ako se setim da dodam jos nesto na dno
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      leading: Icon(icon, size: 22, color: textColor),
      title: Text(
        title,
        style: GoogleFonts.montserrat(
          fontSize: 15,
          color: textColor,
        ),
      ),
      onTap: onTap,
    );
  }
}
