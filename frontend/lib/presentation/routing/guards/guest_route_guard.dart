import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:nook/domain/auth/entities/app_identity.dart';
import 'package:nook/domain/auth/use_cases/watch_identity_use_case.dart';
import 'package:nook/domain/profile/use_cases/watch_own_profile_use_case.dart';

/// Redirects authenticated users away from guest-only routes.
class GuestRouteGuard extends AutoRouteGuard {
  /// Default constructor.
  const GuestRouteGuard(this._watchIdentity, this._watchOwnProfile);

  final WatchIdentityUseCase _watchIdentity;
  final WatchOwnProfileUseCase _watchOwnProfile;

  /// Allows guests through and redirects signed-in users to the appropriate auth screen.
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    if (_watchIdentity().value case AuthenticatedAppIdentity(:final isEmailVerified)) {
      final profile = _watchOwnProfile().value;
      final path = isEmailVerified
          ? profile?.isUsernameConfigured == false
                ? '/auth/username'
                : '/auth/loading'
          : '/auth/verify-email';
      unawaited(router.pushPath(path));
      resolver.next(false);
      return;
    }

    resolver.next();
  }
}
