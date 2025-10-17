import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'playlists.dart';

class AdaptivePlaylists extends StatelessWidget {
  const AdaptivePlaylists({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tus listas de reproducción'),
      ),
      body: Playlists(
        playlistSelected: (playlist) {
          // Navegar usando GoRouter
          final playlistId = playlist.id ?? '';
          final playlistTitle = playlist.snippet?.title ?? 'Sin título';
          
          print('Navegando a playlist: $playlistId - $playlistTitle');
          
          context.go('/playlist/$playlistId?title=${Uri.encodeComponent(playlistTitle)}');
        },
      ),
    );
  }
}
