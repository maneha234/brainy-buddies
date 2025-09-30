class Vegetable1 {
  String name;
  String imageBase64;
  String outlineBase64;

  Vegetable1({
    required this.name,
    required this.imageBase64,
    required this.outlineBase64,
  });

  factory Vegetable1.fromJson(Map<String, dynamic> json) {
    return Vegetable1(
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
