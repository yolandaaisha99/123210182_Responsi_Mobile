import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/game.dart';

class ApiService {
  static const String _baseUrl = 'https://www.freetogame.com/api';

  static Future<List<Game>> fetchGames({int page = 0}) async {
    const int pageSize = 20;

    final response = await http.get(Uri.parse('$_baseUrl/games'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      final int start = page * pageSize;
      final int end = (start + pageSize).clamp(0, data.length);

      if (start >= data.length) return [];

      return data
          .sublist(start, end)
          .map((json) => Game.fromListJson(json))
          .toList();
    } else {
      throw Exception('Gagal memuat game: ${response.statusCode}');
    }
  }

  static Future<List<Game>> searchGames(String query) async {
    final response = await http.get(Uri.parse('$_baseUrl/games'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      final filtered = data.where((json) {
        final title = (json['title'] as String).toLowerCase();
        return title.contains(query.toLowerCase());
      }).toList();

      return filtered.map((json) => Game.fromListJson(json)).toList();
    } else {
      throw Exception('Gagal mencari game: ${response.statusCode}');
    }
  }

  static Future<Game> fetchGameDetail(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/game?id=$id'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Game.fromDetailJson(data);
    } else {
      throw Exception('Gagal memuat detail game: ${response.statusCode}');
    }
  }
}