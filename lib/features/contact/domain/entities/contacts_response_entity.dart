
import 'package:shakti_user_app/features/contact/domain/entities/contacts.dart';

class ContactsResponseEntity {
  final bool isSuccessful;
  final bool isFromReportServer;
  final String? message;
  final List<Contacts>? data;

  const ContactsResponseEntity({
    required this.isSuccessful,
    required this.isFromReportServer,
    this.message,
    this.data,
  });
}