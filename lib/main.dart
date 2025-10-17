import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_state.dart';
import 'src/youtube_layout.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AuthedUserPlaylists()..loadPlaylists(),
      child: const PlaylistsApp(),
    ),
  );
}

class PlaylistsApp extends StatelessWidget {
  const PlaylistsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tus Playlists',
      theme: ThemeData.dark(),
      debugShowCheckedModeBanner: false,
      home: const YouTubeLayout(),
    );
  }
}