import 'package:material_ui/material_ui.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';

class OnboardingContent {
  const OnboardingContent(this.title, this.text, this.icon, this.badges);

  final String title;
  final String text;
  final IconData icon;
  final List<IconData> badges;
}

const onboardingPages = [
  OnboardingContent(
    'Discover Amazing Destinations',
    'Explore breathtaking places around the world and find your next adventure.',
    Icons.landscape_rounded,
    [Icons.beach_access_rounded, Icons.forest_rounded, Icons.castle_rounded],
  ),
  OnboardingContent(
    'Book with Ease',
    'Find and book hotels, flights and tours effortlessly.',
    Icons.hotel_rounded,
    [Icons.flight_rounded, Icons.confirmation_number_rounded, Icons.tour],
  ),
  OnboardingContent(
    'Plan Your Perfect Trip',
    'Create itineraries, save places and get real-time maps.',
    Icons.map_rounded,
    [Icons.route_rounded, Icons.location_on_rounded, Icons.event_rounded],
  ),
  OnboardingContent(
    'Join a Travel Community',
    'Share experiences, get travel tips and connect with fellow travelers.',
    Icons.groups_rounded,
    [Icons.photo_camera_rounded, Icons.forum_rounded, Icons.favorite_rounded],
  ),
];

class OnboardingPage extends StatelessWidget {
  const OnboardingPage(this.content, {super.key});

  final OnboardingContent content;

  static const _badgeSpots = [
    Alignment(-0.95, -0.7),
    Alignment(0.95, -0.35),
    Alignment(-0.6, 0.9),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox.square(
                dimension: 280,
                child: Stack(
                  children: [
                    Center(
                      child: Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          color: context.colors.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          content.icon,
                          size: 110,
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                    for (final (i, badge) in content.badges.indexed)
                      Align(
                        alignment: _badgeSpots[i],
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: context.colors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(badge, color: context.colors.onPrimary),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text(
                content.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                content.text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
