
import 'package:dartz/dartz.dart';
import 'package:shakti_user_app/features/contact/domain/entities/contacts_response_entity.dart';

abstract class ContactsRepository{
  Future<Either<String, ContactsResponseEntity>> getContacts();
}