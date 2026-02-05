
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shakti_user_app/features/contact/domain/usecases/contact_use_cse.dart';
import 'package:shakti_user_app/features/contact/presentration/bloc/contact_event.dart';
import 'package:shakti_user_app/features/contact/presentration/bloc/contact_state.dart';

class ContactBloc extends Bloc<ContactEvent, ContactState>{
  final ContactUseCase useCase;
  ContactBloc(this.useCase) : super(ContactInitial()){
    on<LoadContactEvent>((event, emit) async {
      emit(ContactLoading());
      final result = await useCase();
      result.fold(
          (failure) => emit(ContactError(failure)),
          (response){
            if(response.isSuccessful){
              emit(ContactLoaded(response));
            }else{
              emit(ContactError(response.message ?? "Unknown error"));
            }
          }
      );
    });
  }

}