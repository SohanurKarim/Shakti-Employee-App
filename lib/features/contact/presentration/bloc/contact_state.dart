
import 'package:equatable/equatable.dart';
import 'package:shakti_user_app/features/contact/domain/entities/contacts_response_entity.dart';

abstract class ContactState extends Equatable{
  @override
  List<Object?> get props => [];
}

class ContactInitial extends ContactState{}
class ContactLoading extends ContactState{}
class ContactLoaded extends ContactState{
  final ContactsResponseEntity response;
  ContactLoaded(this.response);
  @override
  List<Object?> get props => [response];
}

class ContactError extends ContactState{
  final String msg;
  ContactError(this.msg);
  @override
  List<Object?> get props => [msg];
}
