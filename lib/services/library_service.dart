import 'package:hive_flutter/hive_flutter.dart';
import '../models/game.dart';

class LibraryService {
  static const String _boxName = 'libraries';

  static Box<Game> get _box => Hive.box<Game>(_boxName);

  static Future<void> init() async {
    await Hive.openBox<Game>(_boxName);
  }

  static List<Game> getLibraries() {
    return _box.values.toList();
  }

  static bool isLibrary(int showId) {
    return _box.containsKey(showId);
  }

  static Future<void> addLibrary(Game show) async {
    await _box.put(show.id, show);
  }

  static Future<void> removeLibrary(int showId) async {
    await _box.delete(showId);
  }

  static List<Game> getAllLibrary() {
    return _box.values.toList(); // ← fix: pakai _box bukan Hive.box('library')
  }

  static Future<void> toggleLibrary(Game show) async {
    if (isLibrary(show.id)) {
      await removeLibrary(show.id);
    } else {
      await addLibrary(show);
    }
  }
}
