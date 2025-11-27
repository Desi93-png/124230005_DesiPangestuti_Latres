import 'package:hive/hive.dart';

part 'amiibo_model.g.dart';

@HiveType(typeId: 1)
class AmiiboModel extends HiveObject {
  @HiveField(0)
  final String amiiboSeries;

  @HiveField(1)
  final String character;

  @HiveField(2)
  final String gameSeries;

  @HiveField(3)
  final String head;

  @HiveField(4)
  final String tail;

  @HiveField(5)
  final String image;

  @HiveField(6)
  final String name;

  @HiveField(7)
  final String type;

  @HiveField(8)
  final String? releaseAu;

  @HiveField(9)
  final String? releaseEu;

  @HiveField(10)
  final String? releaseJp;

  @HiveField(11)
  final String? releaseNa;

  String get id => head + tail;

  AmiiboModel({
    required this.amiiboSeries,
    required this.character,
    required this.gameSeries,
    required this.head,
    required this.tail,
    required this.image,
    required this.name,
    required this.type,
    this.releaseAu,
    this.releaseEu,
    this.releaseJp,
    this.releaseNa,
  });

  factory AmiiboModel.fromJson(Map<String, dynamic> json) {
    return AmiiboModel(
      amiiboSeries: json['amiiboSeries'] ?? '',
      character: json['character'] ?? '',
      gameSeries: json['gameSeries'] ?? '',
      head: json['head'] ?? '',
      tail: json['tail'] ?? '',
      image: json['image'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',

      releaseAu: json['release']?['au'],
      releaseEu: json['release']?['eu'],
      releaseJp: json['release']?['jp'],
      releaseNa: json['release']?['na'],
    );
  }
}
