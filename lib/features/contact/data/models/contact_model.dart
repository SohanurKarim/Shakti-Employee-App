import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/contacts.dart';

part 'contact_model.g.dart';

@HiveType(typeId: 0)
@JsonSerializable()
class ContactModel extends Contacts {
  @HiveField(0)
  final String? name;

  @HiveField(1)
  final String? designation;

  @HiveField(2)
  final String? phone;

  @HiveField(3)
  final String? email;

  @HiveField(4)
  final String? branchCode;

  @HiveField(5)
  final String? photoUrl;

  ContactModel({
    this.name,
    this.designation,
    this.phone,
    this.email,
    this.branchCode,
    this.photoUrl,
  }) : super(
    name: name,
    designation: designation,
    phone: phone,
    email: email,
    branchCode: branchCode,
    photoUrl: photoUrl,
  );

  factory ContactModel.fromJson(Map<String, dynamic> json) =>
      _$ContactModelFromJson(json);

  Map<String, dynamic> toJson() => _$ContactModelToJson(this);
}
