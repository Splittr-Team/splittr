import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

@freezed
class User with _$User {
  const User({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.defaultCurrency,
  });

  static const guest = User(id: 'guest', name: 'Guest');

  @override
  final String? id;
  @override
  final String? name;
  @override
  final String? email;
  @override
  final String? phone;
  @override
  final String? defaultCurrency;
}
