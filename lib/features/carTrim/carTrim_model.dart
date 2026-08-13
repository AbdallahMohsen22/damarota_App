class CarTrim {
  final int? id;
  final String? name;
  final int? carModelId;

  CarTrim({this.id, this.name, this.carModelId});

  factory CarTrim.fromJson(Map<String, dynamic> json) {
    return CarTrim(
      id: json['id'],
      name: json['name'],
      carModelId: json['carModelId'],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CarTrim && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}