class Fruit1 {
  String name;
  String imageBase64;
  String outlineBase64;

  Fruit1({
    required this.name,
    required this.imageBase64,
    required this.outlineBase64,
  });

  factory Fruit1.fromJson(Map<String, dynamic> json) {
    return Fruit1(
      name: json['name'] ?? '',
      imageBase64: json['imageBase64'] ?? '',
      outlineBase64: json['outlineBase64'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'imageBase64': imageBase64,
    'outlineBase64': outlineBase64,
  };
}
