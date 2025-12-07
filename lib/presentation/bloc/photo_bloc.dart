import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pexels/domain/entities/photo.dart';
import 'package:pexels/domain/usecases/fetch_photos.dart';
import 'package:pexels/domain/usecases/search_photos.dart';
import 'package:pexels/presentation/bloc/photo_event.dart';
import 'package:pexels/presentation/bloc/photo_state.dart';

class PhotoBloc extends Bloc<PhotoEvent, PhotoState> {
  final FetchPhotosUseCase fetchPhotos;
  final SearchPhotosUseCase searchPhotos;
  Timer? _debounce;
  String _lastQuery = '';
  final Map<String, List<Photo>> _cache = {};

  PhotoBloc({required this.fetchPhotos, required this.searchPhotos})
    : super(Initial()) {
    on<FetchPhotos>(_onFetchPhotos);
    on<SearchPhotos>(_onSearchPhotos);
  }

  void _onFetchPhotos(FetchPhotos event, Emitter<PhotoState> emit) async {
    emit(Loading());
    try {
      final entities = await fetchPhotos.call();
      _cache[''] = entities;
      emit(Loaded(entities: entities));
    } catch (e) {
      if (e.toString().contains('429')) {
        emit(Error(message: 'Rate limit reached. Try again later.'));
      } else {
        emit(Error(message: e.toString()));
      }
    }
  }

  Future<void> _onSearchPhotos(
    SearchPhotos event,
    Emitter<PhotoState> emit,
  ) async {
    final query = event.query.trim();

    if (query.isEmpty) {
      emit(Loaded(entities: _cache['']!));
    } else if (query == _lastQuery) {
      return;
    }

    _lastQuery = query;

    _debounce?.cancel();

    final completer = Completer<void>();

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        if (_cache.containsKey(query)) {
          emit(Loaded(entities: _cache[query]!));
        } else {
          emit(Loading());
          final result = await searchPhotos.call(query);

          if (!completer.isCompleted) {
            _cache[query] = result;
            emit(Loaded(entities: result));
          }
        }
      } catch (e) {
        if (!completer.isCompleted) {
          if (e.toString().contains('429')) {
            emit(Error(message: 'Rate limit reached. Try again later.'));
          } else {
            emit(Error(message: e.toString()));
          }
        }
      } finally {
        completer.complete();
      }
    });

    await completer.future;
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
