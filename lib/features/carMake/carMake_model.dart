class CarMake {
  final int? id;
  final String? name;
  final String? image;

  CarMake({ this.id,  this.name, this.image});

  // Factory method to parse JSON
  factory CarMake.fromJson(Map<String, dynamic> json) {
    return CarMake(
      id: json['id'] as int,
      name: json['name'] as String,
      image: json['image'] as String?,
    );
  }
}
class CarMakesResponse {
  final List<CarMake> result;

  CarMakesResponse({required this.result});

  // Factory method to parse JSON
  factory CarMakesResponse.fromJson(Map<String, dynamic> json) {
    return CarMakesResponse(
      result: (json['result'] as List)
          .map((item) => CarMake.fromJson(item))
          .toList(),
    );
  }
}
