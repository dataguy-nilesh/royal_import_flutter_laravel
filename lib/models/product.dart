import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

class SubCategory {
  late String id;
  late DocumentReference ref;
  String? name;
  String mainCategory;

  SubCategory({
    String? id,
    DocumentReference? ref,
    this.name,
    required this.mainCategory,
  }) {
    this.id = id ?? DateTime.now().millisecondsSinceEpoch.toString();
    this.ref = ref ??
        FirebaseFirestore.instance.collection("sub_categories").doc(this.id);
  }

  SubCategory copyWith({
    String? id,
    String? name,
    String? mainCategory,
  }) {
    return SubCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      mainCategory: mainCategory ?? this.mainCategory,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'ref': ref,
      'main_category': mainCategory,
    };
  }

  factory SubCategory.fromDocument(DocumentSnapshot source) =>
      SubCategory.fromMap(source.data() as Map<String, dynamic>? ?? {});

  factory SubCategory.fromMap(Map<String, dynamic> map) {
    return SubCategory(
      id: map['id'],
      name: map['name'] ?? '',
      ref: map['ref'] as DocumentReference,
      mainCategory: map['main_category'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory SubCategory.fromJson(String source) =>
      SubCategory.fromMap(json.decode(source));

  @override
  String toString() => 'Category(id: $id, name: $name)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is SubCategory && other.id == id && other.name == name;
  }

  @override
  int get hashCode => id.hashCode ^ name.hashCode;
}

class Brand {
  late String id;
  late DocumentReference ref;
  String? name;
  DocumentReference subCategory;

  Brand({
    String? id,
    DocumentReference? ref,
    required this.subCategory,
    this.name,
  }) {
    this.id = id ?? DateTime.now().millisecondsSinceEpoch.toString();
    this.ref =
        ref ?? FirebaseFirestore.instance.collection("brands").doc(this.id);
  }

  Brand copyWith({
    String? id,
    String? name,
    DocumentReference? ref,
    DocumentReference? subCategory,
  }) {
    return Brand(
      id: id ?? this.id,
      ref: ref ?? this.ref,
      name: name ?? this.name,
      subCategory: subCategory ?? this.subCategory,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ref': ref,
      'name': name,
      'subCategory': subCategory,
    };
  }

  factory Brand.fromMap(Map<String, dynamic> map) {
    return Brand(
      id: map['id'],
      name: map['name'] ?? '',
      subCategory: map['subCategory'] as DocumentReference,
      ref: map['ref'] as DocumentReference,
    );
  }

  String toJson() => json.encode(toMap());

  factory Brand.fromJson(String source) => Brand.fromMap(json.decode(source));

  @override
  String toString() => 'Question(name: $name)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Brand && other.name == name;
  }

  @override
  int get hashCode => name.hashCode;
}

class Product {
  late String id;
  late DocumentReference ref;
  String name;
  DocumentReference subCategoryRef;
  DocumentReference brandRef;
  int qty;
  String? image;
  File? file;

  Product({
    String? id,
    DocumentReference? ref,
    required this.name,
    required this.subCategoryRef,
    required this.brandRef,
    this.qty = 1,
    this.image,
    this.file,
  }) {
    this.id = id ?? DateTime.now().millisecondsSinceEpoch.toString();
    this.ref =
        ref ?? FirebaseFirestore.instance.collection("products").doc(this.id);
  }

  Product copyWith({
    String? id,
    String? name,
    DocumentReference? ref,
    DocumentReference? subCategoryName,
    String? mainCategoryName,
    DocumentReference? brandName,
    int? qty,
    String? image,
    File? file,
  }) {
    return Product(
      id: id ?? this.id,
      ref: ref ?? this.ref,
      name: name ?? this.name,
      subCategoryRef: subCategoryName ?? subCategoryRef,
      brandRef: brandName ?? brandRef,
      qty: qty ?? this.qty,
      image: image ?? this.image,
      file: file ?? this.file,
    );
  }

  String getIndex(int index) {
    switch (index) {
      case 0:
        return qty.toString();
      case 1:
        return "$brandRef $name $subCategoryRef ";
      case 2:
        return "";
      case 3:
        return "";
      case 4:
        return "";
    }
    return '';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'sub_category_name': subCategoryRef,
      'brand_name': brandRef,
      'qty': qty,
      'image': image,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] ?? 0,
      name: map['name'] ?? '',
      subCategoryRef: map['sub_category_name'] ?? '',
      brandRef: map['brand_name'] ?? '',
      qty: map['qty'] ?? 1,
      image: map['image'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Product.fromJson(String source) =>
      Product.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Product(id: $id, name: $name, subCategoryName: $subCategoryRef,brandName: $brandRef, qty: $qty, image: $image, file: $file)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Product &&
        other.id == id &&
        other.name == name &&
        other.subCategoryRef == subCategoryRef &&
        other.brandRef == brandRef &&
        other.qty == qty &&
        other.image == image &&
        other.file == file;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        subCategoryRef.hashCode ^
        brandRef.hashCode ^
        qty.hashCode ^
        image.hashCode ^
        file.hashCode;
  }
}

extension XGetProductFromDocRef on DocumentReference {
  Future<Product?> get product async {
    final doc = await get();
    if (doc.data() != null) {
      return Product.fromMap((doc.data()! as Map<String, dynamic>));
    }
    return null;
  }

  Future<Brand?> get brand async {
    final doc = await get();
    if (doc.data() != null) {
      return Brand.fromMap((doc.data()! as Map<String, dynamic>));
    }
    return null;
  }

  Future<SubCategory?> get subCategory async {
    final doc = await get();
    if (doc.data() != null) {
      return SubCategory.fromMap((doc.data()! as Map<String, dynamic>));
    }
    return null;
  }
}



class CartItem {
  late String id;

  String name;
  String mainCategory;
  String subCategory;
  String brand;
  int qty;
  String? image;

  CartItem({
    String? id,
    required this.name,
    required this.mainCategory,
    required this.subCategory,
    required this.brand,
    this.qty = 1,
    this.image,
  }) {
    this.id = id ?? DateTime.now().millisecondsSinceEpoch.toString();
  }

  CartItem copyWith({
    String? id,
    String? name,
    String? ref,
    String? subCategoryName,
    String? mainCategoryName,
    String? brandName,
    int? qty,
    String? image,
  }) {
    return CartItem(
      id: id ?? this.id,
      name: name ?? this.name,
      mainCategory: mainCategoryName ?? mainCategory,
      subCategory: subCategoryName ?? subCategory,
      brand: brandName ?? brand,
      qty: qty ?? this.qty,
      image: image ?? this.image,
    );
  }

  String getIndex(int index) {
    switch (index) {
      case 0:
        return brand.isEmpty && subCategory.isEmpty && name.isEmpty
            ? ""
            : qty.toString();
      case 1:
        return brand.isEmpty && subCategory.isEmpty && name.isEmpty
            ? mainCategory
            : "$brand $name $subCategory";
      case 2:
        return "           ";
      case 3:
        return "       ";
      case 4:
        return "           ";
    }
    return '';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'main_catefory_name': mainCategory,
      'sub_category_name': subCategory,
      'brand_name': brand,
      'qty': qty,
      'image': image,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: map['id'] ?? 0,
      name: map['name'] ?? '',
      mainCategory: map['main_catefory_name'] ?? '',
      subCategory: map['sub_category_name'] ?? '',
      brand: map['brand_name'] ?? '',
      qty: map['qty'] ?? 1,
      image: map['image'],
    );
  }

  @override
  String toString() {
    return 'Product(id: $id, name: $name, subCategoryName: $subCategory,brandName: $brand, qty: $qty, image: $image, mainCategory: $mainCategory)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CartItem &&
        other.id == id &&
        other.name == name &&
        other.mainCategory == mainCategory &&
        other.subCategory == subCategory &&
        other.brand == brand &&
        other.image == image;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        mainCategory.hashCode ^
        subCategory.hashCode ^
        brand.hashCode ^
        image.hashCode;
  }
}
