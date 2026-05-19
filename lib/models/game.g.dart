part of 'game.dart';

class GameAdapter extends TypeAdapter<Game> {
  @override
  final int typeId = 0;

  @override
  Game read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Game(
      id: fields[0] as int,
      name: fields[1] as String,
      imageUrl: fields[2] as String?,
      mediumImageUrl: fields[3] as String?,
      rating: fields[4] as double?,
      genres: (fields[5] as List).cast<String>(),
      summary: fields[6] as String?,
      genre: fields[7] as String?,
      platform: fields[8] as String?,
      publisher: fields[9] as String?,
      developer: fields[10] as String?,
      releaseDate: fields[11] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Game obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.imageUrl)
      ..writeByte(3)
      ..write(obj.mediumImageUrl)
      ..writeByte(4)
      ..write(obj.rating)
      ..writeByte(5)
      ..write(obj.genres)
      ..writeByte(6)
      ..write(obj.summary)
      ..writeByte(7)
      ..write(obj.genre)
      ..writeByte(8)
      ..write(obj.platform)
      ..writeByte(9)
      ..write(obj.publisher)
      ..writeByte(10)
      ..write(obj.developer)
      ..writeByte(11)
      ..write(obj.releaseDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
