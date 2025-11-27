import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  final int? id;

  @HiveField(1)
  final String fullName;

  @HiveField(2)
  final String nim;

  @HiveField(3)
  final String username;

  @HiveField(4)
  final String password;

  @HiveField(5)
  final String? imagePath;

  UserModel({
    this.id,
    required this.fullName,
    required this.nim,
    required this.username,
    required this.password,
    this.imagePath,
  });
}
