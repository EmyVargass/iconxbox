import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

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