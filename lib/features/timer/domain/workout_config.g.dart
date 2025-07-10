// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_config.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WorkoutConfigAdapter extends TypeAdapter<WorkoutConfig> {
  @override
  final int typeId = 0;

  @override
  WorkoutConfig read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WorkoutConfig(
      workSeconds: fields[0] as int,
      restSeconds: fields[1] as int,
      totalRounds: fields[2] as int,
      totalSets: fields[3] as int,
      getReadyCountdown: fields[4] as int,
    );
  }

  @override
  void write(BinaryWriter writer, WorkoutConfig obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.workSeconds)
      ..writeByte(1)
      ..write(obj.restSeconds)
      ..writeByte(2)
      ..write(obj.totalRounds)
      ..writeByte(3)
      ..write(obj.totalSets)
      ..writeByte(4)
      ..write(obj.getReadyCountdown);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutConfigAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
