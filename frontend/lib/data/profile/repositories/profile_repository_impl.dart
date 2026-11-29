import 'dart:async';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:nook/data/profile/dtos/profile_response_dto.dart';
import 'package:nook/data/profile/mappers/profile_mapper.dart';
import 'package:nook/domain/auth/entities/app_identity.dart';
import 'package:nook/domain/auth/repositories/auth_repository.dart';
import 'package:nook/domain/profile/entities/app_profile.dart';
import 'package:nook/domain/profile/entities/profile_failure.dart';
import 'package:nook/domain/profile/repositories/profile_repository.dart';
import 'package:rxdart/rxdart.dart';

/// A profile repository backed by the Nook API.
class ProfileRepositoryImpl implements ProfileRepository {
  static final _logger = Logger((ProfileRepositoryImpl).toString());

  /// Default constructor.
  ProfileRepositoryImpl(this._dio, {required AuthRepository authRepository}) {
    _authSubscription = authRepository.identity.skip(1).listen(_identityChanged);
    _identityChanged(authRepository.identity.value);
  }

  final Dio _dio;
  final _ownProfile = BehaviorSubject<AppProfile?>.seeded(null);
  final _ownProfileFailure = BehaviorSubject<ProfileFailure?>.seeded(null);
  late final StreamSubscription<AppIdentity> _authSubscription;

  @override
  ValueStream<AppProfile?> get ownProfile => _ownProfile.stream;

  @override
  ValueStream<ProfileFailure?> get ownProfileFailure => _ownProfileFailure.stream;

  /// Saves the username and refreshes the current profile.
  @override
  Future<Result<Unit, ProfileFailure>> saveUsername(String username) async {
    try {
      await _dio.patch<Map<String, Object?>>('/profiles/me/username', data: {'username': username});
      return _refreshOwnProfile();
    } on DioException catch (error) {
      _logger.warning('Could not update the current profile username.', error, error.stackTrace);
      if (error.response?.statusCode == 409) {
        return const Error(UsernameUnavailableProfileFailure());
      }

      if (error.response?.statusCode == 401) {
        return const Error(UnauthenticatedProfileFailure());
      }

      return const Error(UnknownProfileFailure());
    } catch (error, stackTrace) {
      _logger.severe('Could not update the current profile username.', error, stackTrace);
      return const Error(UnknownProfileFailure());
    }
  }

  void _identityChanged(AppIdentity identity) {
    if (identity is AnonymousAppIdentity) {
      _ownProfile.add(null);
      _ownProfileFailure.add(null);
      return;
    }

    _ownProfile.add(null);
    _ownProfileFailure.add(null);
    unawaited(_refreshOwnProfile());
  }

  @override
  Future<Result<Unit, ProfileFailure>> refreshOwnProfile() {
    return _refreshOwnProfile();
  }

  Future<Result<Unit, ProfileFailure>> _refreshOwnProfile() async {
    final result = await _getOwnProfile();
    switch (result) {
      case Success(:final success):
        _ownProfile.add(success);
        _ownProfileFailure.add(null);
        return Success.unit();
      case Error(:final error):
        _ownProfileFailure.add(error);
        return Error(error);
    }
  }

  Future<Result<AppProfile, ProfileFailure>> _getOwnProfile() async {
    try {
      final response = await _dio.get<Map<String, Object?>>('/profiles/me');
      final body = response.data;

      if (body == null) {
        return const Error(UnknownProfileFailure());
      }

      return Success(ProfileMapper.toDomain(ProfileResponseDto.fromJson(body).profile));
    } on DioException catch (error) {
      _logger.warning('Could not load the current profile.', error, error.stackTrace);
      if (error.response?.statusCode == 401) {
        return const Error(UnauthenticatedProfileFailure());
      }

      if (error.response?.statusCode == 404) {
        return const Error(ProfileNotFoundProfileFailure());
      }

      return const Error(UnknownProfileFailure());
    } catch (error, stackTrace) {
      _logger.severe('Could not load the current profile.', error, stackTrace);
      return const Error(UnknownProfileFailure());
    }
  }

  /// Releases the repository's stream resources.
  Future<void> dispose() async {
    await _authSubscription.cancel();
    await _ownProfile.close();
    await _ownProfileFailure.close();
  }
}
