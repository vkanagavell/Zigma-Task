import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/network/dio_client.dart';
import 'core/network/network_bloc.dart';
import 'core/network/network_event.dart';
import 'core/storage/token_storage.dart';
import 'data/local_data_source/local_data_source.dart';
import 'data/remote_data_source/remote_data_source.dart';
import 'data/repository/user_repository_impl.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.white,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.light,
    ),
  );
  // one object of each, created once and shared
  final tokens = TokenStorage();
  final client = DioApiClient(tokenStorage: tokens);
  final repository = UserRepositoryImpl(
    remote: RemoteDataSourceImpl(client),
    local: LocalDataSource(),
    tokens: tokens,
  );

  NetworkBloc().add(NetworkObserve());

  runApp(ZigmaApp(repository: repository));
}
