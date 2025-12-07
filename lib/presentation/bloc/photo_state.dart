import 'package:pexels/domain/entities/photo.dart';

abstract class PhotoState {}

class Initial extends PhotoState {}

class Loading extends PhotoState {}

class Loaded extends PhotoState {
  final List<Photo> entities;

  Loaded({required this.entities});
}

class Error extends PhotoState {
  final String message;

  Error({required this.message});
}
