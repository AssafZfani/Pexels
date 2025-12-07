class PhotoModel {
  final int id;
  final String photographer;
  final SourceModel src;

  PhotoModel({required this.id, required this.photographer, required this.src});

  factory PhotoModel.fromJson(Map<String, dynamic> json) => PhotoModel(
    id: json['id'] as int,
    photographer: json['photographer'] as String,
    src: SourceModel.fromJson(json['src'] as Map<String, dynamic>),
  );
}

class SourceModel {
  final String medium;

  SourceModel({required this.medium});

  factory SourceModel.fromJson(Map<String, dynamic> json) =>
      SourceModel(medium: json['medium'] as String);
}
