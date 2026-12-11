import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/themes/app_colors.dart';
import 'package:wayfern/ui/onboarding/view_models/onboarding_viewmodel.dart';
import 'package:wayfern/ui/onboarding/widgets/onboarding_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({required this.viewModel, super.key});

  final OnboardingViewModel viewModel;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();

  Future<void> _finish() async {
    await widget.viewModel.complete.execute();
    if (mounted) context.go(Routes.login);
  }

  void _next() {
    unawaited(
      _pages.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) {
              final isLast = viewModel.page == onboardingPages.length - 1;
              return Column(
                children: [
                  SizedBox(
                    height: 48,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: isLast
                          ? null
                          : TextButton(
                              onPressed: _finish,
                              child: const Text('Skip'),
                            ),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pages,
                      itemCount: onboardingPages.length,
                      onPageChanged: viewModel.showPage,
                      itemBuilder: (_, i) => OnboardingPage(onboardingPages[i]),
                    ),
                  ),
                  _PageDots(
                    count: onboardingPages.length,
                    current: viewModel.page,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: isLast ? _finish : _next,
                    child: Text(isLast ? 'Get Started' : 'Next'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == current ? 26 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == current ? AppColors.primary : AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
