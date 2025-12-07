import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:pexels/consts.dart';
import 'package:pexels/data/repositories/photo_repository.dart';
import 'package:pexels/domain/usecases/fetch_photos.dart';
import 'package:pexels/domain/usecases/search_photos.dart';
import 'package:pexels/presentation/bloc/photo_bloc.dart';

import 'data/network/http_client.dart';

final GetIt locator = GetIt.instance;

void init() {
  // CORE & EXTERNAL
  locator.registerLazySingleton<http.Client>(
    () => HttpClient(apiKey: pexelsApiKey),
  );

  // DATA LAYER
  locator.registerLazySingleton<PhotoRepository>(
    () => PhotoRepositoryImpl(locator()),
  );

  // DOMAIN LAYER
  locator.registerLazySingleton(() => FetchPhotosUseCase(locator()));
  locator.registerLazySingleton(() => SearchPhotosUseCase(locator()));

  // PRESENTATION LAYER
  locator.registerFactory(
    () => PhotoBloc(fetchPhotos: locator(), searchPhotos: locator()),
  );
}
