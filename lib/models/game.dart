import 'package:hive_flutter/hive_flutter.dart';

part 'game.g.dart';

@HiveType(typeId: 0)
class Game extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String? imageUrl;

  @HiveField(3)
  final String? mediumImageUrl;

  @HiveField(4)
  final double? rating;

  @HiveField(5)
  final List<String> genres;

  @HiveField(6)
  final String? summary;

  @HiveField(7)
  final String? genre;

  @HiveField(8)
  final String? platform;

  @HiveField(9)
  final String? publisher;

  @HiveField(10)
  final String? developer;

  @HiveField(11)
  final String? releaseDate;

  @HiveField(12)
final List<String>? screenshots;

  Game({
    required this.id,
    required this.name,
    this.imageUrl,
    this.mediumImageUrl,
    this.rating,
    this.genres = const [],
    this.summary,
    this.genre,
    this.platform,
    this.publisher,
    this.developer,
    this.releaseDate, this.screenshots,
  });

  factory Game.fromListJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'],
      name: json['title'] ?? '',
      imageUrl: json['thumbnail'],
      mediumImageUrl: json['thumbnail'],
      rating: null,
      genres: json['genre'] != null ? [json['genre']] : [],
      summary: json['short_description'],
      genre: json['genre'],
      platform: json['platform'],
      publisher: json['publisher'],
      developer: json['developer'],
      releaseDate: json['release_date'],
    );
  }

  factory Game.fromDetailJson(Map<String, dynamic> json) {
    final screenshots = json['screenshots'] as List<dynamic>?;
    final String? bigImage = screenshots != null && screenshots.isNotEmpty
        ? screenshots.first['image']
        : json['thumbnail'];

    List<String> genreList = [];
    if (json['genre'] != null) {
      genreList = [json['genre']];
    }

    return Game(
      id: json['id'],
      name: json['title'] ?? '',
      imageUrl: bigImage ?? json['thumbnail'],
      mediumImageUrl: json['thumbnail'],
      rating: null, 
      genres: genreList,
      summary: json['description'] ?? json['short_description'],
      genre: json['genre'],
      platform: json['platform'],
      publisher: json['publisher'],
      developer: json['developer'],
      releaseDate: json['release_date'],
    );
  }
}