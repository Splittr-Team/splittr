import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import 'package:sky_network/sky_network.dart';
import 'package:splittr/features/auth/data/models/create_user_payload.dart';
import 'package:splittr/features/auth/data/models/user_model.dart';
import 'package:splittr/features/profile/data/models/profile_settings_model.dart';
import 'package:splittr/features/profile/data/models/update_profile_settings_payload.dart';
import 'package:splittr/features/profile/data/models/update_user_payload.dart';

part 'auth_api_client.g.dart';

@lazySingleton
@RestApi(baseUrl: '/v1/users')
abstract class AuthApiClient {
  @factoryMethod
  factory AuthApiClient(Dio dio) = _AuthApiClient;

  @POST('/')
  Future<UserModel> createUser(@Body() CreateUserPayload body);

  @GET('/me')
  Future<UserModel> getMe();

  @DELETE('/me')
  Future<void> deleteMe();

  @PATCH('/me')
  Future<UserModel> updateMe(@Body() UpdateUserPayload body);

  @GET('/me/settings')
  Future<ProfileSettingsModel> getSettings();

  @PATCH('/me/settings')
  Future<ProfileSettingsModel> updateSettings(
    @Body() UpdateProfileSettingsPayload body,
  );
}
