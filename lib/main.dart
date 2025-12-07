import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pexels/injection.dart' as di;
import 'package:pexels/presentation/bloc/photo_bloc.dart';
import 'package:pexels/presentation/pages/main_page.dart';

void main() {
  di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => di.locator<PhotoBloc>(),
    child: MaterialApp(home: const MainPage()),
  );
}
