import 'package:damarota_new/features/carModel/carModel.dart';

class CarModelServiceMock {
  final Map<int, List<CarModel>> mockData;

  CarModelServiceMock({required this.mockData});

  Future<List<CarModel>> getCarModelsByMakeId(int carMakeId) async {
    await Future.delayed(const Duration(milliseconds: 300)); // تأخير وهمي
    return mockData[carMakeId] ?? [];
  }
}