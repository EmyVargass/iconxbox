import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class YouTubeLayout extends StatefulWidget {
  const YouTubeLayout({super.key});

  @override
  State<YouTubeLayout> createState() => _YouTubeLayoutState();
}

class _YouTubeLayoutState extends State<YouTubeLayout> {
  String? selectedPlaylistId;
  String selectedPlaylistName = 'Selecciona una playlist';

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    if (isMobile) {
      return Scaffold(
        appBar: AppBar(
          title: Text(selectedPlaylistName),
          centerTitle: false,
        ),
        drawer: Drawer(
          child: PlaylistSidebar(
            onPlaylistSelected: (playlistId, playlistName) {
              setState(() {
                selectedPlaylistId = playlistId;
                selectedPlaylistName = playlistName;
              });
              Navigator.pop(context);
            },
            selectedPlaylistId: selectedPlaylistId,
          ),
        ),
        body: selectedPlaylistId != null
            ? VideoGrid(playlistId: selectedPlaylistId!, isMobile: true)
            : const WelcomeScreen(),
      );
    } else {
      return Scaffold(
        body: Row(
          children: [
            Container(
              width: 280,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  right: BorderSide(
                    color: Theme.of(context).dividerColor,
                    width: 1,
                  ),
                ),
              ),
              child: PlaylistSidebar(
                onPlaylistSelected: (playlistId, playlistName) {
                  setState(() {
                    selectedPlaylistId = playlistId;
                    selectedPlaylistName = playlistName;
                  });
                },
                selectedPlaylistId: selectedPlaylistId,
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      border: Border(
                        bottom: BorderSide(
                          color: Theme.of(context).dividerColor,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.playlist_play,
                          size: 28,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          selectedPlaylistName,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: selectedPlaylistId != null
                        ? VideoGrid(playlistId: selectedPlaylistId!, isMobile: false)
                        : const WelcomeScreen(),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }
}

class PlaylistSidebar extends StatelessWidget {
  final Function(String, String) onPlaylistSelected;
  final String? selectedPlaylistId;

  const PlaylistSidebar({
    required this.onPlaylistSelected,
    this.selectedPlaylistId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthedUserPlaylists>(
      builder: (context, authedUser, _) {
        final playlists = authedUser.playlists;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Icon(
                    Icons.video_library,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Mis Playlists',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: playlists.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text(
                              'Cargando playlists...',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: playlists.length,
                      itemBuilder: (context, index) {
                        final playlist = playlists[index];
                        final snippet = playlist['snippet'] ?? {};
                        final id = playlist['id'];
                        final isSelected = selectedPlaylistId == id;

                        return PlaylistTile(
                          playlist: playlist,
                          isSelected: isSelected,
                          onTap: () => onPlaylistSelected(
                            id,
                            snippet['title'] ?? 'Sin título',
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class PlaylistTile extends StatelessWidget {
  final Map<String, dynamic> playlist;
  final bool isSelected;
  final VoidCallback onTap;

  const PlaylistTile({
    required this.playlist,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final snippet = playlist['snippet'] ?? {};
    final thumbnails = snippet['thumbnails'] ?? {};
    final contentDetails = playlist['contentDetails'] ?? {};

    String? thumbnailUrl;
    if (thumbnails['medium']?['url'] != null) {
      thumbnailUrl = thumbnails['medium']['url'];
    } else if (thumbnails['default']?['url'] != null) {
      thumbnailUrl = thumbnails['default']['url'];
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected 
            ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: thumbnailUrl != null
              ? Image.network(
                  thumbnailUrl,
                  width: 50,
                  height: 38,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 50,
                      height: 38,
                      color: Colors.grey[300],
                      child: const Icon(Icons.playlist_play, size: 20),
                    );
                  },
                )
              : Container(
                  width: 50,
                  height: 38,
                  color: Colors.grey[300],
                  child: const Icon(Icons.playlist_play, size: 20),
                ),
        ),
        title: Text(
          snippet['title'] ?? 'Sin título',
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected 
                ? Theme.of(context).colorScheme.primary
                : null,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${contentDetails['itemCount'] ?? 0} videos',
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

// VideoGrid y YouTubeVideoCard deben estar en otro archivo, pero si están aquí, adaptados igual:
class VideoGrid extends StatelessWidget {
  final String playlistId;
  final bool isMobile;

  const VideoGrid({required this.playlistId, this.isMobile = false, super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthedUserPlaylists>(
      builder: (context, authedUser, _) {
        final playlistItems = authedUser.playlistItems(playlistId: playlistId);

        if (playlistItems.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  'Cargando videos...',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isMobile ? 1 : 3,
              childAspectRatio: isMobile ? 16 / 9 : 16 / 12,
              crossAxisSpacing: isMobile ? 12 : 16,
              mainAxisSpacing: isMobile ? 12 : 16,
            ),
            itemCount: playlistItems.length,
            itemBuilder: (context, index) {
              final item = playlistItems[index];
              return YouTubeVideoCard(videoItem: item, isMobile: isMobile);
            },
          ),
        );
      },
    );
  }
}

class YouTubeVideoCard extends StatelessWidget {
  final Map<String, dynamic> videoItem;
  final bool isMobile;

  const YouTubeVideoCard({required this.videoItem, this.isMobile = false, super.key});

  @override
  Widget build(BuildContext context) {
    final snippet = videoItem['snippet'] ?? {};
    final thumbnails = snippet['thumbnails'] ?? {};

    String? thumbnailUrl;
    if (thumbnails['medium']?['url'] != null) {
      thumbnailUrl = thumbnails['medium']['url'];
    } else if (thumbnails['default']?['url'] != null) {
      thumbnailUrl = thumbnails['default']['url'];
    } else if (thumbnails['high']?['url'] != null) {
      thumbnailUrl = thumbnails['high']['url'];
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Reproducir: ${snippet['title'] ?? "Sin título"}'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
        child: isMobile
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
                  child: SizedBox(
                    width: 120,
                    height: 90,
                    child: thumbnailUrl != null
                        ? Image.network(
                            thumbnailUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[300],
                                child: const Icon(Icons.play_circle_outline, size: 32),
                              );
                            },
                          )
                        : Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.play_circle_outline, size: 32),
                          ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          snippet['title'] ?? 'Sin título',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        if (snippet['videoOwnerChannelTitle'] != null)
                          Text(
                            snippet['videoOwnerChannelTitle'],
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      child: thumbnailUrl != null
                          ? Image.network(
                              thumbnailUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.play_circle_outline, size: 48),
                                );
                              },
                            )
                          : Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.play_circle_outline, size: 48),
                            ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            snippet['title'] ?? 'Sin título',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 2),
                        if (snippet['videoOwnerChannelTitle'] != null)
                          Text(
                            snippet['videoOwnerChannelTitle'],
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      ),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.playlist_play,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            '¡Selecciona una playlist!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Elige una playlist del panel izquierdo para ver sus videos',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}