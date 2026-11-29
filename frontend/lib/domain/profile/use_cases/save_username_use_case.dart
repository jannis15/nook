import 'package:multiple_result/multiple_result.dart';
import 'package:nook/domain/profile/entities/profile_failure.dart';
import 'package:nook/domain/profile/repositories/profile_repository.dart';

/// Saves the username for the current profile.
class SaveUsernameUseCase {
  /// Default constructor.
  const SaveUsernameUseCase(this._profileRepository);

  final ProfileRepository _profileRepository;

  /// Saves [username] for the current profile.
  Future<Result<Unit, ProfileFailure>> call(String username) {
    return _profileRepository.saveUsername(username);
  }
}
