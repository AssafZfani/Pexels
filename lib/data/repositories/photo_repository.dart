import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pexels/consts.dart';
import 'package:pexels/data/models/photo.dart';
import 'package:pexels/domain/entities/photo.dart';

abstract class PhotoRepository {
  Future<List<Photo>> fetchPhotos();

  Future<List<Photo>> searchPhotos(String query);
}

class PhotoRepositoryImpl implements PhotoRepository {
  final http.Client client;

  PhotoRepositoryImpl(this.client);

  @override
  Future<List<Photo>> fetchPhotos() async {
    final response = await client.get(Uri.parse(pexelsPhotosUrl));
    return _handleResponse(response);
  }

  List<Photo> _handleResponse(http.Response response) {
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);

      final List<dynamic> jsonList = jsonResponse['photos'] as List<dynamic>;

      return _mapJsonListToEntityList(jsonList);
    } else {
      throw Exception('Failed to load photos...');
    }
  }

  List<Photo> _mapJsonListToEntityList(List<dynamic> jsonList) {
    return jsonList.map((json) {
      final model = PhotoModel.fromJson(json);
      return Photo(
        id: model.id,
        photographer: model.photographer,
        image: model.src.medium,
      );
    }).toList();
  }

  @override
  Future<List<Photo>> searchPhotos(String query) async {
    final url = '$searchPhotosUrl=$query&per_page=45';
    final response = await client.get(Uri.parse(url));
    return _handleResponse(response);
  }
}
