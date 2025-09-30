class Vegetable {
  final String name;
  final String image;
  final String sound;

  Vegetable({required this.name, required this.image, required this.sound});

  factory Vegetable.fromMap(Map<dynamic, dynamic> map) {
    return Vegetable(
      name: map['name'] ?? '',
      image: map['image'] ?? '',
      sound: map['sound'] ?? '',
    );
  }
}
