import 'package:flutter/material.dart';
import 'package:damarota_new/generated/l10n.dart';

/// Translates PostFormConstants dropdown values for DISPLAY only.
/// The underlying value bound to widgets (DropdownMenuItem.value, business
/// logic comparisons, API payloads) MUST remain the raw English string —
/// this function is only ever used inside a `child:` / `Text()`, never
/// assigned back to a business variable.
class PostFormValueTranslator {
  static String translate(BuildContext context, String? raw) {
    if (raw == null || raw.isEmpty) return raw ?? '';
    switch (raw) {
      // Warranty
      case 'UAE Agent Warranty':
        return S.of(context).warrantyUAEAgent;
      case 'Certified Warranty':
        return S.of(context).warrantyCertified;
      case 'Seller Warranty Until Registration':
        return S.of(context).warrantySellerUntilRegistration;
      case 'Seller Warranty Until Delivery':
        return S.of(context).warrantySellerUntilDelivery;

      // Selling Country
      case 'Selling In UAE only':
        return S.of(context).sellingCountryUAEOnly;
      case 'Selling To Export only':
        return S.of(context).sellingCountryExportOnly;
      case 'UAE & Export Selling':
        return S.of(context).sellingCountryUAEAndExport;

      // Payment Method
      case 'Cash Payment':
        return S.of(context).paymentMethodCash;
      case 'Bank Loan':
        return S.of(context).paymentMethodBankLoan;
      case 'Personal Cheques':
        return S.of(context).paymentMethodPersonalCheques;
      case 'Cash Payment & Bank Loan':
        return S.of(context).paymentMethodCashAndBankLoan;

      // Rent Type
      case 'Daily':
        return S.of(context).rentTypeDaily;
      case 'Weekly':
        return S.of(context).rentTypeWeekly;
      case 'Monthly':
        return S.of(context).rentTypeMonthly;
      case 'Yearly':
        return S.of(context).rentTypeYearly;

      // Location
      case 'Dubai':
        return S.of(context).locationDubai;
      case 'Sharjah':
        return S.of(context).locationSharjah;
      case 'Ajman':
        return S.of(context).locationAjman;
      case 'RAK':
        return S.of(context).locationRAK;
      case 'Fujairah':
        return S.of(context).locationFujairah;
      case 'Abu Dhabi':
        return S.of(context).locationAbuDhabi;
      case 'UAQ':
        return S.of(context).locationUAQ;
      case 'Al Ain':
        return S.of(context).locationAlAin;

      // Non-cash price options
      case 'Ask us':
        return S.of(context).nonCashAskUs;
      case 'Add price':
        return S.of(context).nonCashAddPrice;

      // Asking / Typing price options
      case 'Asking':
        return S.of(context).priceOptionAsking;
      case 'Typing...':
        return S.of(context).priceOptionTyping;

      default:
        return raw;
    }
  }
}
