import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_data.g.dart';

@JsonSerializable()
class UserData extends Equatable {
  final String name;
  final String lastname;

  const UserData({
    required this.name,
    required this.lastname,
  });

  factory UserData.fromJson(Map<String, dynamic> json) => _$UserDataFromJson(json);
  Map<String, dynamic> toJson() => _$UserDataToJson(this);

  @override
  List<Object> get props => [name, lastname];

  @override
  String toString() => '$name $lastname';
}