import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:sky_architecture/sky_architecture.dart';
import 'package:sky_network/sky_network.dart';
import 'package:splittr/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:splittr/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:splittr/features/profile/data/mappers/profile_mappers.dart';
import 'package:splittr/features/profile/data/models/update_profile_settings_payload.dart';
import 'package:splittr/features/profile/data/models/update_user_payload.dart';
import 'package:splittr/features/profile/domain/entities/profile.dart';
import 'package:splittr/features/profile/domain/entities/profile_settings.dart';
import 'package:splittr/features/profile/domain/repositories/profile_repository.dart';

@LazySingleton(as: ProfileRepository)
final class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(
    this._apiCallHandler,
    this._remoteDataSource,
    this._localDataSource,
  );

  final ApiCallHandler _apiCallHandler;
  final ProfileRemoteDataSource _remoteDataSource;
  final ProfileLocalDataSource _localDataSource;

  @override
  FutureEitherFailure<Profile> getProfile() async {
    final result = await _apiCallHandler.handle(
      _remoteDataSource.getProfile,
    );

    return result.fold(
      (failure) async {
        final cached = await _localDataSource.getProfile();
        if (cached != null) {
          return Right(cached.toDomain());
        }
        return Left(failure);
      },
      (profileModel) async {
        await _localDataSource.saveProfile(profileModel.toIsar());
        return Right(profileModel.toDomain());
      },
    );
  }

  @override
  FutureEitherFailure<Profile> updateProfile({
    String? name,
    String? defaultCurrency,
  }) async {
    final payload = UpdateUserPayload(
      name: name,
      defaultCurrency: defaultCurrency,
    );
    final result = await _apiCallHandler.handle(
      () => _remoteDataSource.updateProfile(payload),
    );

    return result.fold(
      Left.new,
      (profileModel) async {
        await _localDataSource.saveProfile(profileModel.toIsar());
        return Right(profileModel.toDomain());
      },
    );
  }

  @override
  FutureEitherFailure<Profile> uploadAvatar(File file) async {
    final result = await _apiCallHandler.handle(
      () => _remoteDataSource.uploadAvatar(file),
    );

    return result.fold(
      Left.new,
      (profileModel) async {
        await _localDataSource.saveProfile(profileModel.toIsar());
        return Right(profileModel.toDomain());
      },
    );
  }

  @override
  FutureEitherFailure<ProfileSettings> getProfileSettings() async {
    final result = await _apiCallHandler.handle(
      _remoteDataSource.getProfileSettings,
    );

    return result.fold(
      (failure) async {
        final cached = await _localDataSource.getProfileSettings();
        if (cached != null) {
          return Right(cached.toDomain());
        }
        return Left(failure);
      },
      (settingsModel) async {
        await _localDataSource.saveProfileSettings(settingsModel.toIsar());
        return Right(settingsModel.toDomain());
      },
    );
  }

  @override
  FutureEitherFailure<ProfileSettings> updateProfileSettings({
    bool? autoAcceptFriendRequests,
  }) async {
    final payload = UpdateProfileSettingsPayload(
      autoAcceptFriendRequests: autoAcceptFriendRequests,
    );
    final result = await _apiCallHandler.handle(
      () => _remoteDataSource.updateProfileSettings(payload),
    );

    return result.fold(
      Left.new,
      (settingsModel) async {
        await _localDataSource.saveProfileSettings(settingsModel.toIsar());
        return Right(settingsModel.toDomain());
      },
    );
  }
}
