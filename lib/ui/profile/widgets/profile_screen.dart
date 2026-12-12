import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/messages/view_models/messages_viewmodel.dart';
import 'package:wayfern/ui/profile/view_models/profile_viewmodel.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Consumer(
        builder: (context, ref, _) {
          final state = ref.watch(profileViewModelProvider);
          final name = state.name;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              CircleAvatar(
                radius: 44,
                backgroundColor: context.colors.primary,
                child: Text(
                  name.isEmpty ? '?' : name[0].toUpperCase(),
                  style: TextStyle(
                    color: context.colors.onPrimary,
                    fontSize: 32,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                state.email,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.colors.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              _MenuItem(
                icon: Icons.favorite_border,
                label: 'Wishlist (${state.favoriteCount})',
                onTap: () => context.push(Routes.wishlist),
              ),
              _MenuItem(
                icon: Icons.notifications_none,
                label: 'Notifications',
                onTap: () => context.push(Routes.notifications),
              ),
              _MenuItem(
                icon: Icons.luggage_outlined,
                label: 'My trips',
                onTap: () => context.push(Routes.trips),
              ),
              _MenuItem(
                icon: Icons.mail_outline,
                label: 'Messages',
                badge: ref.watch(unreadMessageCountProvider),
                onTap: () => context.push(Routes.messages),
              ),
              _MenuItem(
                icon: Icons.forum_outlined,
                label: 'Community',
                onTap: () => context.push(Routes.community),
              ),
              _MenuItem(
                icon: Icons.settings_outlined,
                label: 'Settings',
                onTap: () => context.push(Routes.settings),
              ),
              _MenuItem(
                icon: Icons.logout,
                label: state.isGuest ? 'Sign in' : 'Log out',
                // The router moves to login once the session ends.
                onTap: ref.read(profileViewModelProvider.notifier).signOut,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// A count shown before the arrow. Nothing is shown for zero.
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        tileColor: context.colors.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Icon(icon, color: context.colors.primary),
        title: Text(label),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badge > 0)
              Badge(
                label: Text(badge > 9 ? '9+' : '$badge'),
                backgroundColor: context.colors.primary,
                textColor: context.colors.onPrimary,
              ),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
