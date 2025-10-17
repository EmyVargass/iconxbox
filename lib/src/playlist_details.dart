import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class PlaylistDetails extends StatelessWidget {
  const PlaylistDetails({
    required this.playlistId,
    required this.playlistName,
    super.key,
  });
  final String playlistId;
  final String playlistName;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthedUserPlaylists>(
      builder: (context, authedUser, _) {
        final playlistItems = authedUser.playlistItems(playlistId: playlistId);
        if (playlistItems.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        return _PlaylistDetailsListView(playlistItems: playlistItems);
      },
    );
  }
}

class _PlaylistDetailsListView extends StatelessWidget {
  final List playlistItems;
  const _PlaylistDetailsListView({required this.playlistItems});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: playlistItems.length,
      itemBuilder: (context, index) {
        final item = playlistItems[index];
        final snippet = item.snippet;
        final thumbnails = snippet?.thumbnails;
        
        // Obtener la mejor miniatura disponible
        String? thumbnailUrl;
        if (thumbnails?.medium?.url != null) {
          thumbnailUrl = thumbnails!.medium!.url;
        } else if (thumbnails?.default_?.url != null) {
          thumbnailUrl = thumbnails!.default_!.url;
        } else if (thumbnails?.high?.url != null) {
          thumbnailUrl = thumbnails!.high!.url;
        }
        
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: thumbnailUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      thumbnailUrl,
                      width: 80,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 80,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.video_library, color: Colors.grey),
                        );
                      },
                    ),
                  )
                : Container(
                    width: 80,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.video_library, color: Colors.grey),
                  ),
            title: Text(
              snippet?.title ?? 'Sin título',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                if (snippet?.videoOwnerChannelTitle != null)
                  Text(
                    snippet!.videoOwnerChannelTitle!,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                const SizedBox(height: 2),
                if (snippet?.publishedAt != null)
                  Text(
                    _formatDate(snippet!.publishedAt!),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
            onTap: () {
              // Aquí podrías agregar navegación a un reproductor de video
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Video: ${snippet?.title ?? "Sin título"}'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        );
      },
    );
  }
  
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 365) {
      return 'hace ${(difference.inDays / 365).floor()} año${(difference.inDays / 365).floor() > 1 ? 's' : ''}';
    } else if (difference.inDays > 30) {
      return 'hace ${(difference.inDays / 30).floor()} mes${(difference.inDays / 30).floor() > 1 ? 'es' : ''}';
    } else if (difference.inDays > 0) {
      return 'hace ${difference.inDays} día${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return 'hace ${difference.inHours} hora${difference.inHours > 1 ? 's' : ''}';
    } else {
      return 'hace un momento';
    }
  }
}
