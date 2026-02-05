
import 'package:dio/dio.dart';
import 'package:shakti_user_app/features/contact/data/models/contact_model.dart';
import 'package:shakti_user_app/features/contact/data/models/contacts_response_model.dart';

abstract class ContactRemoteDataSource{
  Future<ContactsResponseModel> getContacts();
}

class ContactRemoteDataSourceImpl implements ContactRemoteDataSource{
  final Dio dio;

  ContactRemoteDataSourceImpl(this.dio);

  @override
  Future<ContactsResponseModel> getContacts() async{
    final response = await dio.get('');
    if(response.statusCode == 200){
      return ContactsResponseModel(
          isSuccessful: true,
          isFromReportServer: false,
        message: 'Contacts fetched successfully',
        data: (response.data as List)
          .map((e) => ContactModel.fromJson(e)).toList(),
      );
    }else{
      throw Exception('Failed to load contacts');
    }
  }

}