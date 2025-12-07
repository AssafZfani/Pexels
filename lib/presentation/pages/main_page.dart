import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pexels/domain/entities/photo.dart';
import 'package:pexels/presentation/bloc/photo_bloc.dart';
import 'package:pexels/presentation/bloc/photo_event.dart';
import 'package:pexels/presentation/bloc/photo_state.dart';
import 'package:pexels/presentation/widgets/cached_image.dart';
import 'package:pexels/utils/image_cache_manager.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final _controller = TextEditingController();
  final cacheManager = ImageCacheManager(maxEntries: 100);

  @override
  void initState() {
    super.initState();
    context.read<PhotoBloc>().add(FetchPhotos());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(title: const Text('Pexels photos')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: 'Search photos...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              context.read<PhotoBloc>().add(SearchPhotos(query: value));
            },
          ),
        ),
        Expanded(
          child: Center(
            child: BlocBuilder<PhotoBloc, PhotoState>(
              builder: (context, state) {
                if (state is Loading) {
                  return const CircularProgressIndicator();
                } else if (state is Loaded) {
                  return _buildGridView(state.entities);
                } else if (state is Error) {
                  return Text(
                    'Error: ${state.message}',
                    style: const TextStyle(color: Colors.red),
                  );
                } else {
                  // Initial or unhandled state
                  return const Text('Press the button to load data.');
                }
              },
            ),
          ),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () {
        context.read<PhotoBloc>().add(FetchPhotos());
      },
      child: const Icon(Icons.refresh),
    ),
  );

  Widget _buildGridView(List<Photo> entities) => GridView.builder(
    padding: const EdgeInsets.all(8),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 0.75,
    ),
    itemCount: entities.length,
    itemBuilder: (context, index) {
      final entity = entities[index];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: entity.image.isNotEmpty
                ? CachedImage(url: entity.image, cache: cacheManager)
                : const Icon(Icons.photo, size: 40),
          ),
          const SizedBox(height: 4),
          Text(
            entity.photographer,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      );
    },
  );
}
