import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthedUserPlaylists extends ChangeNotifier {
  // Tu API key aquí:
  final String apiKey = 'AIzaSyAOGgHH4CDpitgVeFT6fhXVJ1WFFKFM42A';

  // Cambia este canalId si quieres mostrar otro canal
  String channelId = 'UC_x5XG1OV2P6uZZ5FSM9Ttw'; // Google Developers por defecto

  final List<Map<String, dynamic>> _playlists = [];
  List<Map<String, dynamic>> get playlists => UnmodifiableListView(_playlists);

  final Map<String, List<Map<String, dynamic>>> _playlistItems = {};
  List<Map<String, dynamic>> playlistItems({required String playlistId}) {
    if (!_playlistItems.containsKey(playlistId)) {
      _playlistItems[playlistId] = [];
      _retrievePlaylist(playlistId);
    }
    return UnmodifiableListView(_playlistItems[playlistId]!);
  }

  Future<void> loadPlaylists() async {
    _playlists.clear();

    String url =
      'https://www.googleapis.com/youtube/v3/playlists?part=snippet,contentDetails&channelId=$channelId&maxResults=50&key=$apiKey';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final items = data['items'] as List;
        _playlists.addAll(items.map((e) => e as Map<String, dynamic>));
        notifyListeners();
      } else {
        print('Error cargando playlists: ${response.body}');
        notifyListeners();
      }
    } catch (e) {
      print('Error en la petición: $e');
      notifyListeners();
    }
  }

  Future<void> _retrievePlaylist(String playlistId) async {
    String url =
      'https://www.googleapis.com/youtube/v3/playlistItems?part=snippet,contentDetails&maxResults=25&playlistId=$playlistId&key=$apiKey';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final items = data['items'] as List;
        _playlistItems[playlistId]!.addAll(items.map((e) => e as Map<String, dynamic>));
        notifyListeners();
      } else {
        print('Error cargando videos: ${response.body}');
        notifyListeners();
      }
    } catch (e) {
      print('Error en la petición: $e');
      notifyListeners();
    }
  }
}