class Subcategory {
  final int id;
  final String name;
  final String image;
  final int count;
  final bool isHide;

  Subcategory({
    required this.id,
    required this.name,
    required this.image,
    required this.count,
    required this.isHide,
  });

  factory Subcategory.fromJson(Map<String, dynamic> json) {
    return Subcategory(
      id: json['id'],
      name: json['name'],
      image: json['image'],
      count: json['count'],
      isHide: json['isHide'] == 1 || json['isHide'] == true,
    );
  }
}
