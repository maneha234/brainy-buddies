class AlphabetItem {
  final String letter;
  final String word;
  final String image;
  final String audio;

  AlphabetItem({
    required this.letter,
    required this.word,
    required this.image,
    required this.audio,
  });

  factory AlphabetItem.fromMap(Map<String, dynamic> map) {
    return AlphabetItem(
      letter: map['letter'] ?? '',
      word: map['word'] ?? '',
      image: map['image'] ?? '',
      audio: map['audio'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'letter': letter,
      'word': word,
      'image': image,
      'audio': audio,
    };
  }
}