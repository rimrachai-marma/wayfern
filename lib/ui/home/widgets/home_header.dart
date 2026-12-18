import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/core/ui/photo.dart';
import 'package:wayfern/ui/core/ui/snackbar.dart';
import 'package:wayfern/ui/location/widgets/location_sheet.dart';

const _heroImage =
    'https://images.unsplash.com/photo-1506905925346-21bda4d32df4'
    '?auto=format&fit=crop&w=900&q=75';

/// Photo banner with location, headline and search entry.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    required this.userName,
    required this.locationLabel,
    required this.isLocating,
    super.key,
  });

  final String? userName;
  final String? locationLabel;
  final bool isLocating;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final name = userName;
    return Stack(
      children: [
        const Positioned.fill(child: Photo(_heroImage)),
        const Positioned.fill(child: ColoredBox(color: Color(0x66000000))),
        Padding(
          padding: EdgeInsets.fromLTRB(20, top + 24, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LocationRow(
                label: isLocating
                    ? 'Finding your location…'
                    : locationLabel ?? 'Set your location',
              ),
              const SizedBox(height: 20),
              if (name != null && name.isNotEmpty)
                Text(
                  'Hi, $name',
                  style: const TextStyle(color: Colors.white70),
                ),
              const SizedBox(height: 4),
              const Text(
                'Easily discover, plan, and explore top destinations.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              const _SearchRow(),
            ],
          ),
        ),
      ],
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => showLocationPicker(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.white),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
        Material(
          color: Colors.white,
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: 'Notifications',
            // The dot shows only while something is unread.
            icon: Consumer(
              builder: (context, ref, child) {
                final unread = ref.watch(
                  notificationRepositoryProvider.select(
                    (all) => all.any((n) => !n.read),
                  ),
                );
                return Badge(
                  smallSize: 9,
                  isLabelVisible: unread,
                  backgroundColor: AppColors.alert,
                  child: child,
                );
              },
              child: const Icon(Icons.notifications, color: AppColors.primary),
            ),
            onPressed: () => context.push(Routes.notifications),
          ),
        ),
      ],
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => context.push(Routes.search()),
              child: const SizedBox(
                height: 56,
                child: Row(
                  children: [
                    SizedBox(width: 18),
                    Icon(Icons.search, color: AppColors.muted),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Where do you want to go?',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox.square(
          dimension: 56,
          child: IconButton.filled(
            tooltip: 'Voice search',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            icon: const Icon(Icons.mic_none_rounded, color: Colors.white),
            onPressed: () =>
                showMessage(context, 'Voice search is not built yet'),
          ),
        ),
      ],
    );
  }
}
