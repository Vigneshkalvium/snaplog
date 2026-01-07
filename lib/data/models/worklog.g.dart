// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worklog.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WorkLogAdapter extends TypeAdapter<WorkLog> {
  @override
  final int typeId = 0;

  @override
  WorkLog read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WorkLog(
      date: fields[0] as DateTime,
      photoPath: fields[1] as String?,
      isSubmitted: fields[2] as bool,
      submittedAt: fields[3] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, WorkLog obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.photoPath)
      ..writeByte(2)
      ..write(obj.isSubmitted)
      ..writeByte(3)
      ..write(obj.submittedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkLogAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
