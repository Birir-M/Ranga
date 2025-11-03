import 'package:hive/hive.dart';
import 'package:academic_timetable/data/models/unit_model.dart';

class UnitAdapter extends TypeAdapter<UnitModel> {
  @override
  final int typeId = 0;

  @override
  UnitModel read(BinaryReader reader) {
    return UnitModel.fromJson(reader.readMap().cast<String, dynamic>());
  }

  @override
  void write(BinaryWriter writer, UnitModel obj) {
    writer.writeMap(obj.toJson());
  }
}
