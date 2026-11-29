import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:nook/domain/auth/entities/app_identity.dart';
import 'package:nook/domain/auth/use_cases/watch_identity_use_case.dart';
import 'package:nook/domain/profile/use_cases/watch_own_profile_use_case.dart';

/// Restricts username completion to authenticated users with an incomplete profile.
class UsernameRouteGuard extends AutoRouteGuard {
  /// Default constructor.
  const UsernameRouteGuard(this._watchIdentity, this._watchOwnProfile);

  final WatchIdentityUseCase _watchIdentity;
  final WatchOwnProfileUseCase _watchOwnProfile;

  /// Allows users with a verified email and a profile still missing a username through.
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final identity = _watchIdentity().value;
    final profile = _watchOwnProfile().value;
    if (identity case AuthenticatedAppIdentity(:final isEmailVerified) when isEmailVerified) {
      if (profile?.isUsernameConfigured == false) {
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
