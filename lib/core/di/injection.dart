import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shakti_user_app/features/auth/domain/usecases/send_device_info_use_case.dart';
import 'package:shakti_user_app/features/contact/data/datasources/contact_remote_data_source.dart';
import 'package:shakti_user_app/features/contact/data/repositories/contact_repository_impl.dart';
import 'package:shakti_user_app/features/contact/domain/repositories/contact_repository.dart';
import 'package:shakti_user_app/features/contact/domain/usecases/contact_use_cse.dart';
import 'package:shakti_user_app/features/contact/presentration/bloc/contact_bloc.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_use_case.dart';
import '../../features/auth/presentration/bloc/auth_bloc.dart';
import '../../features/contact/data/datasources/contact_local_data_source.dart';
import '../network/dio_client.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Dio
  sl.registerLazySingleton<Dio>(() => DioClient().dio);

  // Auth feature
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => SendDeviceInfoUseCase(sl()));
  sl.registerFactory(() => AuthBloc(sl(), sl()));

  // Contact feature
  sl.registerLazySingleton<ContactRemoteDataSource>(() => ContactRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<ContactLocalDataSource>(() => ContactLocalDataSourceImpl());
  sl.registerLazySingleton<ContactsRepository>(() => ContactRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton(() => ContactUseCase(sl()));
  sl.registerFactory(() => ContactBloc(sl()));
}
