import 'package:wayfern/data/repositories/auth/auth_repository.dart';
import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';
import 'package:wayfern/utils/command.dart';
import 'package:wayfern/utils/result.dart';

class SplashViewModel extends ViewModel {
  SplashViewModel({
    required AuthRepository authRepository,
    required DestinationRepository destinationRepository,
  }) : _auth = authRepository,
       _destinations = destinationRepository;

  /// Long enough for the logo animation to finish.
  static const minimumDuration = Duration(milliseconds: 2200);

  final AuthRepository _auth;
  final DestinationRepository _destinations;

  late final load = Command0<void>(() async {
    await Future.wait([
      _auth.restore(),
      _destinations.load(),
      Future<void>.delayed(minimumDuration),
    ]);
    return const Result.ok(null);
  });
}
