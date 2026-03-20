class Product {
  final int? id;
  final String title;
  final String artist;
  final int year;
  final String category;
  final String description;
  final int createdBy;

  Product({
    this.id,
    required this.title,
    required this.artist,
    required this.year,
    required this.category,
    required this.description,
    required this.createdBy,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'year': year,
      'category': category,
      'description': description,
      'createdBy': createdBy,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int?,
      title: json['title'] as String,
      artist: json['artist'] as String,
      year: json['year'] as int,
      category: json['category'] as String,
      description: json['description'] as String,
      createdBy: json['createdBy'] as int,
    );
  }
}
