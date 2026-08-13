// نموذج بيانات الاتفاقيات


import '../enum/agreement_enum.dart';

class UserAgreementModel {
  final SubscriptionStepStatus? receiptStatus;
  final SubscriptionStepStatus? contractStatus;
  final String? paymentMethod;
  final String? selectedPackage;

  UserAgreementModel({
    this.receiptStatus,
    this.contractStatus,
    this.paymentMethod,
    this.selectedPackage,
  });

  factory UserAgreementModel.fromJson(Map<String, dynamic> json) {
    return UserAgreementModel(
      receiptStatus: json['receiptStatus'] != null
          ? SubscriptionStepStatus.values[json['receiptStatus']]
          : null,
      contractStatus: json['contractStatus'] != null
          ? SubscriptionStepStatus.values[json['contractStatus']]
          : null,
      paymentMethod: json['paymentMethod'] as String?,
      selectedPackage: json['selectedPackage'] as String?,
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'receiptStatus': receiptStatus?.index,
      'contractStatus': contractStatus?.index,
      'paymentMethod': paymentMethod,
      'selectedPackage': selectedPackage,
    };
  }
}
