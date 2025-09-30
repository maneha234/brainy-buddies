class BodyPart {
  final String name;
  final String image; // base64
  final String sound; // base64

  BodyPart({required this.name, required this.image, required this.sound});

  factory BodyPart.fromMap(Map<dynamic, dynamic> map) {
    return BodyPart(
      name: map['name'] ?? '',
      image: map['image'] ?? '',
      sound: map['sound'] ?? '',
    );
  }
}