class PostTypeConfig {
  static const Map<String, Map<String, dynamic>> postTypes = {
    'sellNew': {
      'id': 'sellNew',
      'label': 'Sell New',
      'businessGate': 'Sell',
      'conditionMotor': 'New',
      'isRent': false,
      'addPost': {
        'technical': {
          'carCondition': 'New',
          'mileageLabel': 'Kms/Mile',
          'mileageHint': 'Zero',
          'showMileageValue': false,
        },
        'specification': {
          'showCarMakeOrigin': true,
          'showRegionalSpecs': true,
          'showSteeringSide': true,
        },
        'highlights': {
          'location': true,
          'sellingCountry': true,
          'warranty': true,
          'damages': false,
        },
        'price': {
          'type': 'uae',
          'paymentMethod': true,
          'uaePrice': true,
          'currentBid': false,
          'dailyPrice': false,
          'rentType': false,
        },
      },
    },
    'sellUsed': {
      'id': 'sellUsed',
      'label': 'Sell Used',
      'businessGate': 'Sell',
      'conditionMotor': 'Used',
      'isRent': false,
      'addPost': {
        'technical': {
          'carCondition': 'Used',
          'mileageLabel': 'Kms/Mile',
          'mileageHint': 'Numbers Millage',
          'showMileageValue': true,
        },
        'specification': {
          'showCarMakeOrigin': true,
          'showRegionalSpecs': true,
          'showSteeringSide': true,
        },
        'highlights': {
          'location': true,
          'sellingCountry': true,
          'warranty': true,
          'damages': false,
        },
        'price': {
          'type': 'uae',
          'paymentMethod': true,
          'uaePrice': true,
          'currentBid': false,
          'dailyPrice': false,
          'rentType': false,
        },
      },
    },
    'sellDamage': {
      'id': 'sellDamage',
      'label': 'Sell Damage',
      'businessGate': 'Sell',
      'conditionMotor': 'Damage',
      'isRent': false,
      'addPost': {
        'technical': {
          'carCondition': 'Damage',
          'mileageLabel': 'Kms/Mile',
          'mileageHint': 'Numbers Millage',
          'showMileageValue': true,
        },
        'specification': {
          'showCarMakeOrigin': true,
          'showRegionalSpecs': true,
          'showSteeringSide': true,
        },
        'highlights': {
          'location': true,
          'sellingCountry': true,
          'warranty': false,
          'damages': true,
          'showPrimarySecondaryDamage': true,
        },
        'price': {
          'type': 'uae',
          'paymentMethod': false,
          'uaePrice': true,
          'currentBid': false,
          'dailyPrice': false,
          'rentType': false,
        },
      },
    },
    'auctionDamage': {
      'id': 'auctionDamage',
      'label': 'Auction Damage',
      'businessGate': 'Auction',
      'conditionMotor': 'Damage',
      'isRent': false,
      'addPost': {
        'technical': {
          'carCondition': 'Damage',
          'mileageLabel': 'Kms/Mile',
          'mileageHint': 'Numbers Millage',
          'showMileageValue': true,
        },
        'specification': {
          'showCarMakeOrigin': true,
          'showRegionalSpecs': true,
          'showSteeringSide': true,
        },
        'highlights': {
          'location': true,
          'sellingCountry': true,
          'warranty': false,
          'damages': true,
          'showPrimarySecondaryDamage': true,
        },
        'price': {
          'type': 'currentBid',
          'paymentMethod': false,
          'uaePrice': false,
          'currentBid': true,
          'dailyPrice': false,
          'rentType': false,
        },
      },
    },
    'auctionUsed': {
      'id': 'auctionUsed',
      'label': 'Auction Used',
      'businessGate': 'Auction',
      'conditionMotor': 'Used',
      'isRent': false,
      'addPost': {
        'technical': {
          'carCondition': 'Used',
          'mileageLabel': 'Kms/Mile',
          'mileageHint': 'Numbers Millage',
          'showMileageValue': true,
        },
        'specification': {
          'showCarMakeOrigin': true,
          'showRegionalSpecs': true,
          'showSteeringSide': true,
        },
        'highlights': {
          'location': true,
          'sellingCountry': true,
          'warranty': true,
          'damages': true,
          'showPrimarySecondaryDamage': false,
        },
        'price': {
          'type': 'currentBid',
          'paymentMethod': false,
          'uaePrice': false,
          'currentBid': true,
          'dailyPrice': false,
          'rentType': false,
        },
      },
    },
    'rent': {
      'id': 'rent',
      'label': 'Rent',
      'businessGate': 'Rental',
      'conditionMotor': '',
      'isRent': true,
      'addPost': {
        'technical': {
          'carCondition': false,
          'mileageLabel': false,
          'mileageHint': false,
          'showMileageValue': false,
        },
        'specification': {
          'showCarMakeOrigin': false,
          'showRegionalSpecs': false,
          'showSteeringSide': false,
        },
        'highlights': {
          'location': true,
          'sellingCountry': false,
          'warranty': false,
          'damages': false,
          'showPrimarySecondaryDamage': false,
        },
        'price': {
          'type': 'rent',
          'paymentMethod': false,
          'uaePrice': false,
          'currentBid': false,
          'dailyPrice': true,
          'rentType': true,
        },
      },
    },
  };

  static Map<String, dynamic> getPostTypeConfig(String? postTypeId) {
    return postTypes[postTypeId] ?? postTypes['sellNew']!;
  }
}
