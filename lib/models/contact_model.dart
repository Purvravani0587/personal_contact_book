import 'package:hive/hive.dart';

part 'contact_model.g.dart';

@HiveType(typeId: 0)
class Contact extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String phone;

  @HiveField(3)
  String? email;

  @HiveField(4)
  String? address;

  @HiveField(5)
  String? imagePath;

  @HiveField(6)
  bool isFavorite;

  @HiveField(7)
  String category;

  @HiveField(8)
  String? notes;

  @HiveField(9)
  String? secondaryPhone;

  @HiveField(10)
  DateTime createdAt;

  Contact({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.address,
    this.imagePath,
    this.isFavorite = false,
    this.category = 'Personal',
    this.notes,
    this.secondaryPhone,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Contact copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? address,
    String? imagePath,
    bool? isFavorite,
    String? category,
    String? notes,
    String? secondaryPhone,
    DateTime? createdAt,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      imagePath: imagePath ?? this.imagePath,
      isFavorite: isFavorite ?? this.isFavorite,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      secondaryPhone: secondaryPhone ?? this.secondaryPhone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'imagePath': imagePath,
        'isFavorite': isFavorite,
        'category': category,
        'notes': notes,
        'secondaryPhone': secondaryPhone,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        email: json['email'] as String?,
        address: json['address'] as String?,
        imagePath: json['imagePath'] as String?,
        isFavorite: json['isFavorite'] as bool? ?? false,
        category: json['category'] as String? ?? 'Personal',
        notes: json['notes'] as String?,
        secondaryPhone: json['secondaryPhone'] as String?,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
      );
}
