
import 'package:dartz/dartz.dart';
import 'package:shakti_user_app/features/contact/data/datasources/contact_remote_data_source.dart';
import 'package:shakti_user_app/features/contact/domain/entities/contacts_response_entity.dart';
import 'package:shakti_user_app/features/contact/domain/repositories/contact_repository.dart';

import '../datasources/contact_local_data_source.dart';
import '../models/contact_model.dart';

class ContactRepositoryImpl implements ContactsRepository{
  final ContactRemoteDataSource remoteDataSource;
  final ContactLocalDataSource localDataSource;

  ContactRepositoryImpl(this.remoteDataSource, this.localDataSource);

  @override
  Future<Either<String, ContactsResponseEntity>> getContacts() async{
    try{
      // Step 1️⃣: Try loading from Hive (cache)
      final cachedContacts = await localDataSource.getCachedContacts();

      if (cachedContacts != null && cachedContacts.isNotEmpty) {
        return Right(ContactsResponseEntity(
          isSuccessful: true,
          isFromReportServer: false,
          message: 'Loaded from cache',
          data: cachedContacts,
        ));
      }

      final result = await remoteDataSource.getContacts();
      // Step 3️⃣: Cache result
      if (result.data != null && result.data!.isNotEmpty) {
        await localDataSource.cacheContacts(result.data!.cast<ContactModel>());
      }
      return right(result);
    }catch(e){
      return left(e.toString());
    }
  }

}