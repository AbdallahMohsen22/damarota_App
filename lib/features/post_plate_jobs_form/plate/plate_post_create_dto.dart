
class PlatePostCreateDTO {
  final String? userId;
  final int? subCategoryId;
  final String? plateCity;
  final String? plateCode;
  final String? plateNumber;
  final double? sellingPriceNumber;
  final String? priceType;
  final bool priceNegotiation;
  final String? numberType;
  final String? plateType;

  final String? asking;
  final double? typingNumder;
  final String? sellingPriceasking;

  PlatePostCreateDTO({
    this.userId,
    this.subCategoryId,
    this.plateCity,
    this.plateCode,
    this.plateNumber,
    this.sellingPriceNumber,
    this.priceType,
    this.priceNegotiation = false,
    this.numberType,
    this.plateType,
    this.asking,
    this.typingNumder,
    this.sellingPriceasking,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'userId': userId,
      'subCategoryId': subCategoryId,
      'plateCity': plateCity ?? '',
      'plateCode': plateCode ?? '',
      'plateNumber': plateNumber ?? '',
      'sellingPriceNumber': sellingPriceNumber,
      'priceType': priceType ?? '',
      'priceNegotiation': priceNegotiation,
      'numberType': numberType ?? '',
      'plateType': plateType ?? '',
      'asking': asking,
      'typingNumder': typingNumder,
      'sellingPriceasking': sellingPriceasking,
    };
  }

  /// PascalCase for .NET [FromBody] PlatePostCreateDTO.
  Map<String, dynamic> toJsonPascalCase() {
    return <String, dynamic>{
      'UserId': userId,
      'SubCategoryId': subCategoryId,
      'PlateCity': plateCity ?? '',
      'PlateCode': plateCode ?? '',
      'PlateNumber': plateNumber ?? '',
      'SellingPriceNumber': sellingPriceNumber,
      'PriceType': priceType ?? '',
      'PriceNegotiation': priceNegotiation,
      'NumberType': numberType ?? '',
      'PlateType': plateType ?? '',
      'Asking': asking,
      'TypingNumder': typingNumder,
      'SellingPriceasking': sellingPriceasking,
    };
  }
}
