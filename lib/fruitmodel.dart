class Fruit {
  final String name;
  final String image;
  final String sound;

  Fruit({required this.name, required this.image, required this.sound});

  factory Fruit.fromMap(Map<dynamic, dynamic> map) {
    return Fruit(
      name: map['name'] ?? '',
      image: map['image'] ?? '',
      sound: map['sound'] ?? '',
    );
  }
}
