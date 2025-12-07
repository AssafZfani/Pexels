import 'package:pexels/data/repositories/photo_repository.dart';
import 'package:pexels/domain/entities/photo.dart';

class FetchPhotosUseCase {
  final PhotoRepository photoRepository;

  FetchPhotosUseCase(this.photoRepository);

  Future<List<Photo>> call() async => await photoRepository.fetchPhotos();
}
