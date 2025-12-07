abstract class PhotoEvent {}

class FetchPhotos extends PhotoEvent {}

class SearchPhotos extends PhotoEvent {
  final String query;

  SearchPhotos({required this.query});
}
