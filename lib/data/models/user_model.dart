import 'package:call_recording/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  UserModel({
    required int userId,
    required String token,
    required String email,
  }) : super(
          userId: userId,
          token: token,
          email: email,
        );

  factory UserModel.fromJson(Map<String, dynamic> json, String email) {
    return UserModel(
      userId: json['userId'],
      token: json['token'],
      email: email,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'token': token,
    };
  }
}
