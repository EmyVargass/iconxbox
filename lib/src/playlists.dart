import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

typedef PlaylistsListSelected = void Function(dynamic playlist);

class Playlists extends StatelessWidget {
  const Playlists({required this.playlistSelected, super.key});

  final PlaylistsListSelected playlistSelected;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthedUserPlaylists>(
      builder: (context, authedUser, child) {
        final playlists = authedUser.playlists;
        if (playlists.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        return _PlaylistsListView(
          items: playlists,
          playlistSelected: playlistSelected,
        );
      },
    );
  }
}

class _PlaylistsListView extends StatelessWidget {
  final List items;
  final PlaylistsListSelected playlistSelected;
  const _PlaylistsListView({required this.items, required this.playlistSelected});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final playlist = items[index];
        final snippet = playlist['snippet'] ?? {};
        return ListTile(
          title: Text(snippet['title'] ?? 'Sin título'),
          onTap: () => playlistSelected(playlist),
        );
      },
    );
  }
}