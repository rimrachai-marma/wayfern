import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/core/ui/offline_banner.dart';
import 'package:wayfern/ui/messages/view_models/messages_viewmodel.dart';

/// Hosts the bottom navigation tabs.
class ShellScreen extends ConsumerWidget {
  const ShellScreen({required this.shell, super.key});

  final StatefulNavigationShell shell;

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.explore_outlined, Icons.explore, 'Explore'),
    (Icons.map_outlined, Icons.map, 'Map'),
    (Icons.event_note_outlined, Icons.event_note, 'Bookings'),
    (Icons.person_outline, Icons.person, 'Profile'),
  ];

  /// The Profile tab holds Messages, so it shows a dot for unread ones.
  static const _profileIndex = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUnread = ref.watch(unreadMessageCountProvider) > 0;
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: shell),
          const OfflineBanner(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              for (final (i, (icon, activeIcon, label)) in _items.indexed)
                Expanded(
                  child: _NavItem(
                    icon: i == shell.currentIndex ? activeIcon : icon,
                    label: label,
                    active: i == shell.currentIndex,
                    showDot: i == _profileIndex && hasUnread,
                    onTap: () => shell.goBranch(
                      i,
                      initialLocation: i == shell.currentIndex,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  /// A small dot on the icon, for something new inside this tab.
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final color = active
        ? context.colors.primary
        : context.colors.onSurfaceVariant;
    return InkResponse(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Badge(
            isLabelVisible: showDot,
            smallSize: 9,
            backgroundColor: Colors.redAccent,
            child: Icon(icon, size: 27, color: color),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
