
import 'package:freezed_annotation/freezed_annotation.dart';

@JsonSerializable()
class Contacts {
  final String? name;
  final String? designation;
  final String? phone;
  final String? email;
  final String? branchCode;
  final String? photoUrl;

  Contacts({
    this.name,
    this.designation,
    this.phone,
    this.email,
    this.branchCode,
    this.photoUrl,
  });
}