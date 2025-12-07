import 'package:flutter/material.dart';
import 'package:pexels/utils/image_cache_manager.dart';

class CachedImage extends StatefulWidget {
  final String url;
  final ImageCacheManager cache;

  const CachedImage({super.key, required this.url, required this.cache});

  @override
  State<CachedImage> createState() => _CachedImageState();
}

class _CachedImageState extends State<CachedImage> {
  ImageProvider? _image;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  void _loadImage() {
    setState(() {
      _loading = true;
      _error = false;
    });

    widget.cache
        .fetch(widget.url)
        .then((img) {
          if (!mounted) return;
          setState(() {
            _image = img;
            _loading = false;
          });
        })
        .catchError((e) {
          if (!mounted) return;
          setState(() {
            _error = true;
            _loading = false;
          });
        });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Container(
        color: Colors.grey[300],
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error) {
      return GestureDetector(
        onTap: _loadImage,
        child: Container(
          color: Colors.grey[300],
          child: const Center(child: Icon(Icons.refresh)),
        ),
      );
    }

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image(image: _image!, fit: BoxFit.cover),
      ),
    );
  }
}
