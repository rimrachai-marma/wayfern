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
    final state = ref.watch(profileViewModelProvider);
    final unread = ref.watch(unreadMessageCountProvider);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            _Header(state),
            const SizedBox(height: 16),
            _Stats(state),
            const SizedBox(height: 24),
            const _SectionLabel('My travel'),
            _MenuGroup(
              children: [
                _MenuItem(
                  icon: Icons.favorite_border,
                  label: 'Wishlist',
                  onTap: () => context.push(Routes.wishlist),
                ),
                _MenuItem(
                  icon: Icons.luggage_outlined,
                  label: 'My trips',
                  onTap: () => context.push(Routes.trips),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const _SectionLabel('Social'),
            _MenuGroup(
              children: [
                _MenuItem(
                  icon: Icons.mail_outline,
                  label: 'Messages',
                  badge: unread,
                  onTap: () => context.push(Routes.messages),
                ),
                _MenuItem(
                  icon: Icons.forum_outlined,
                  label: 'Community',
                  onTap: () => context.push(Routes.community),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const _SectionLabel('App'),
            _MenuGroup(
              children: [
                _MenuItem(
                  icon: Icons.notifications_none,
                  label: 'Notifications',
                  onTap: () => context.push(Routes.notifications),
                ),
                _MenuItem(
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  onTap: () => context.push(Routes.settings),
                ),
              ],
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              // The router moves to login once the session ends.
              onPressed: ref.read(profileViewModelProvider.notifier).signOut,
              icon: Icon(state.isGuest ? Icons.login : Icons.logout),
              label: Text(state.isGuest ? 'Sign in' : 'Log out'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: state.isGuest
                    ? context.colors.primary
                    : context.colors.error,
                side: BorderSide(
                  color: state.isGuest
                      ? context.colors.primary
                      : context.colors.error.withValues(alpha: 0.5),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Avatar, name and email on a soft teal card.
class _Header extends StatelessWidget {
  const _Header(this.state);

  final ProfileState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final name = state.name;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primary.withValues(alpha: 0.28),
            colors.surfaceContainer,
          ],
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: colors.primary, width: 2),
            ),
            child: CircleAvatar(
              radius: 40,
              backgroundColor: colors.primary,
              child: Text(
                name.isEmpty ? '?' : name[0].toUpperCase(),
                style: TextStyle(
                  color: colors.onPrimary,
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            state.email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Three numbers that open the matching screens.
class _Stats extends StatelessWidget {
  const _Stats(this.state);

  final ProfileState state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Stat(
          icon: Icons.favorite,
          value: state.favoriteCount,
          label: 'Saved',
          onTap: () => context.push(Routes.wishlist),
        ),
        const SizedBox(width: 12),
        _Stat(
          icon: Icons.luggage,
          value: state.tripCount,
          label: 'Trips',
          onTap: () => context.push(Routes.trips),
        ),
        const SizedBox(width: 12),
        _Stat(
          icon: Icons.confirmation_number,
          value: state.bookingCount,
          label: 'Bookings',
          onTap: () => context.go(Routes.bookings),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final int value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Expanded(
      child: Material(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Icon(icon, size: 20, color: colors.primary),
                const SizedBox(height: 6),
                Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          letterSpacing: 1,
          fontWeight: FontWeight.w600,
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Rows share one rounded card, separated by thin lines.
class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 60,
                color: context.colors.outlineVariant.withValues(alpha: 0.5),
              ),
            child,
          ],
        ],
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
    final colors = context.colors;
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: colors.primary.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: colors.primary),
      ),
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badge > 0)
            Badge(
              label: Text(badge > 9 ? '9+' : '$badge'),
              backgroundColor: colors.primary,
              textColor: colors.onPrimary,
            ),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: onTap,
    );
  }
}
