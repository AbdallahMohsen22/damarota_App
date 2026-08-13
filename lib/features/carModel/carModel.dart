class CarModel {
  final int? id;
  final String? name;
  final int? carMakeId;
  final dynamic carMake;
  final dynamic carTrim;
  CarModel({
    this.id,
    this.name,
    this.carMakeId,
    this.carMake,
    this.carTrim,
  });

  // Factory method to create CarModel from JSON
  factory CarModel.fromJson(Map<String, dynamic> json) {
    return CarModel(
      id: json['id'] as int,
      name: json['name'] as String,
      carMakeId: json['carMakeId'] as int,
      carMake: json['carMake'],
      carTrim: json['carTrim'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'carMakeId': carMakeId,
      'carMake': carMake,
      'carTrim': carTrim,
    };
  }
}
