import 'package:json_annotation/json_annotation.dart';
import 'package:shakti_user_app/features/contact/data/models/contact_model.dart';
import '../../domain/entities/contacts.dart';
import '../../domain/entities/contacts_response_entity.dart';

part 'contacts_response_model.g.dart';

@JsonSerializable()
class ContactsResponseModel extends ContactsResponseEntity {
  const ContactsResponseModel({
    required super.isSuccessful,
    required super.isFromReportServer,
    super.message,
    super.data,
  });

  factory ContactsResponseModel.fromJson(Map<String, dynamic> json) {
    return ContactsResponseModel(
      isSuccessful: json['isSuccessful'] ?? false,
      isFromReportServer: json['isFromReportServer'] ?? false,
      message: json['message'],
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => ContactModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => _$ContactsResponseModelToJson(this);
}
