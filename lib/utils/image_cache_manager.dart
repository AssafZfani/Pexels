import 'dart:async';

import 'package:flutter/material.dart';

class ImageCacheManager {
  final int maxEntries;
  final Map<String, ImageProvider> _cache = {};
  final List<String> _keys = [];
  int networkFetchCount = 0;

  ImageCacheManager({this.maxEntries = 100});

  ImageProvider? get(String url) => _cache[url];

  Future<ImageProvider> fetch(String url) async {
    if (_cache.containsKey(url)) return _cache[url]!;

    // Load image from network
    networkFetchCount++;
    final networkImage = NetworkImage(url);

    // Precache the image
    final completer = Completer<ImageProvider>();
    final imageStream = networkImage.resolve(const ImageConfiguration());
    late ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        imageStream.removeListener(listener);
        _addToCache(url, networkImage);
        completer.complete(networkImage);
      },
      onError: (error, _) {
        imageStream.removeListener(listener);
        completer.completeError(error);
      },
    );
    imageStream.addListener(listener);
    return completer.future;
  }

  void _addToCache(String url, ImageProvider image) {
    if (_cache.length >= maxEntries) {
      final oldestKey = _keys.removeAt(0);
      _cache.remove(oldestKey);
    }
    _cache[url] = image;
    _keys.add(url);
  }
}
