import 'package:material_ui/material_ui.dart';

import '../state/home_tabs.dart';
import 'look.dart';

/// The floating bar with the three tabs, and the round button for adding.
class HomeBar extends StatelessWidget {
  const HomeBar({
    super.key,
    required this.tab,
    required this.onTab,
    required this.addLabel,
    required this.onAdd,
    required this.profileNeedsName,
  });

  final HomeTab tab;
  final ValueChanged<HomeTab> onTab;
  final String addLabel;
  final VoidCallback onAdd;
  final bool profileNeedsName;

  static const _height = 64.0;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    // Lists fade out behind the bar.
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [night.withValues(alpha: 0), night],
        stops: const [0, 0.7],
      ),
    ),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
        child: Row(
          children: [
            Expanded(
              child: Material(
                color: panel,
                shape: const StadiumBorder(side: BorderSide(color: line)),
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  height: _height,
                  child: Row(
                    children: [
                      _item(HomeTab.discover, Icons.explore, 'Discover'),
                      _item(HomeTab.yours, Icons.event_available, 'Your plans'),
                      _item(
                        HomeTab.profile,
                        Icons.person,
                        'Profile',
                        dot: profileNeedsName,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Tooltip(
              message: addLabel,
              child: Material(
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: Ink(
                  width: _height,
                  height: _height,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [mint, green, Color(0xFF1E8C74)],
                      stops: [0, 0.5, 1],
                    ),
                  ),
                  child: InkWell(
                    onTap: onAdd,
                    child: const Icon(Icons.add, color: onGreen, size: 30),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _item(HomeTab item, IconData icon, String label, {bool dot = false}) {
    final color = item == tab ? cream : muted;
    return Expanded(
      child: Semantics(
        selected: item == tab,
        button: true,
        child: InkWell(
          onTap: () => onTab(item),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Badge(
                isLabelVisible: dot,
                backgroundColor: gold,
                child: Icon(icon, size: 23, color: item == tab ? green : muted),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                // The bar has a fixed height, so its text does too.
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
