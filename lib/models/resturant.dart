import 'package:app/models/partner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RestaurantData {
  final String? id;
  final String businessType;
  final String tradingName;
  final String businessName;
  final String abnOrAcn;
  final DocumentReference owner;
  final String address;
  final String estMonthlyRequirement;
  final String businessYear;
  final String restaurantImage;
  final List<PartnerDetails> partners;
  final String? contract;

  RestaurantData({
    this.id,
    required this.businessType,
    required this.tradingName,
    required this.businessName,
    required this.abnOrAcn,
    required this.owner,
    required this.address,
    required this.estMonthlyRequirement,
    required this.businessYear,
    required this.restaurantImage,
    this.partners = const [],
    this.contract,
  });

  factory RestaurantData.fromJson(Map<String, dynamic> json) {
    return RestaurantData(
      id: json['id'] ?? '',
      businessType: json['businessType'] ?? '',
      tradingName: json['tradingName'] ?? '',
      businessName: json['businessName'] ?? '',
      abnOrAcn: json['abnOrAcn'] ?? '',
      owner: json['owner'],
      contract: json['contract'],
      address: json['address'] ?? '',
      estMonthlyRequirement: json['estMonthlyRequirement'] ?? '',
      businessYear: json['businessYear'] ?? '',
      restaurantImage: json['restaurantImage'] ?? '',
      partners: json['partners'] != null
          ? List<PartnerDetails>.from(
              json['partners']?.map((x) => PartnerDetails.fromMap(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id ?? '',
      'businessType': businessType,
      'tradingName': tradingName,
      'businessName': businessName,
      'abnOrAcn': abnOrAcn,
      'owner': owner,
      'contract': contract,
      'address': address,
      'estMonthlyRequirement': estMonthlyRequirement,
      'businessYear': businessYear,
      'restaurantImage': restaurantImage,
      'partners': partners.map((e) => e.toMap()).toList(),
    };
  }

  RestaurantData copyWith({
    String? id,
    String? businessType,
    String? tradingName,
    String? businessName,
    String? abnOrAcn,
    DocumentReference? owner,
    String? contactNo,
    String? address,
    String? contract,
    String? estMonthlyRequirement,
    String? businessYear,
    String? restaurantImage,
    List<PartnerDetails>? partners,
  }) {
    return RestaurantData(
      id: id ?? this.id,
      businessType: businessType ?? this.businessType,
      tradingName: tradingName ?? this.tradingName,
      businessName: businessName ?? this.businessName,
      abnOrAcn: abnOrAcn ?? this.abnOrAcn,
      owner: owner ?? this.owner,
      address: address ?? this.address,
      contract: contract ?? this.contract,
      estMonthlyRequirement:
          estMonthlyRequirement ?? this.estMonthlyRequirement,
      businessYear: businessYear ?? this.businessYear,
      restaurantImage: restaurantImage ?? this.restaurantImage,
      partners: partners ?? this.partners,
    );
  }
}
