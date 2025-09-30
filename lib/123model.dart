class CountingItem {
  final String number;
  final String word;
  final List<String> images;
  final String? audio;


  CountingItem({
    required this.number,
    required this.word,
    required this.images,
    this.audio,

  });

  factory CountingItem.fromMap(Map<String, dynamic> map) {
    List<String> imageList = [];

    if (map['images'] != null) {
      if (map['images'] is List) {
        imageList = List<String>.from(map['images']);
      } else if (map['images'] is String) {
        imageList = [map['images']];
      }
    }

    return CountingItem(
      number: map['number'] ?? '',
      word: map['word'] ?? '',
      images: imageList,
      audio: map['audio'],
    );
  }


}