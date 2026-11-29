import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:nook/domain/auth/entities/app_identity.dart';
import 'package:nook/domain/auth/use_cases/watch_identity_use_case.dart';
import 'package:nook/domain/profile/entities/app_profile.dart';
import 'package:nook/domain/profile/use_cases/watch_own_profile_use_case.dart';

/// Restricts protected routes to authenticated users with a verified email and configured username.
class AuthRouteGuard extends AutoRouteGuard {
  /// Default constructor.
  const AuthRouteGuard(this._watchIdentity, this._watchOwnProfile);

  final WatchIdentityUseCase _watchIdentity;
  final WatchOwnProfileUseCase _watchOwnProfile;

  /// Checks whether the user can enter a protected route and redirects if needed.
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final identity = _watchIdentity().value;
    if (identity case AuthenticatedAppIdentity(:final isEmailVerified)) {
      if (!isEmailVerified) {
        unawaited(router.pushPath('/auth/verify-email'));
        resolver.next(false);
        return;
      }

      if (_watchOwnProfile().value case AppProfile(:final isUsernameConfigured)) {
        if (!isUsernameConfigured) {
          unawaited(router.pushPath('/auth/username'));
          resolver.next(false);
          return;
        }

        resolver.next();
        return;
      }

      unawaited(router.pushPath('/auth/loading'));
      resolver.next(false);
      return;
    }

    unawaited(router.pushPath('/auth/login'));
    resolver.next(false);
  }
}
