
import 'package:dartz/dartz.dart';
import 'package:shakti_user_app/features/contact/domain/entities/contacts_response_entity.dart';
import 'package:shakti_user_app/features/contact/domain/repositories/contact_repository.dart';

class ContactUseCase{
  final ContactsRepository repository;

  ContactUseCase(this.repository);

  Future<Either<String, ContactsResponseEntity>> call() async{
    return await repository.getContacts();
  }
}