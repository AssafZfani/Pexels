import 'package:pexels/data/repositories/photo_repository.dart';
import 'package:pexels/domain/entities/photo.dart';

class SearchPhotosUseCase {
  final PhotoRepository photoRepository;

  SearchPhotosUseCase(this.photoRepository);

  Future<List<Photo>> call(String url) async =>
      await photoRepository.searchPhotos(url);
}
