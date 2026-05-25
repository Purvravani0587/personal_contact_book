import 'dart:io';
import 'package:flutter/material.dart';
import '../utils/helpers.dart';

class ContactAvatar extends StatelessWidget {
  final String name;
  final String? imagePath;
  final double radius;
  final double fontSize;

  const ContactAvatar({
    super.key,
    required this.name,
    this.imagePath,
    this.radius = 28,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    if (imagePath != null && imagePath!.isNotEmpty) {
      final file = File(imagePath!);
      if (file.existsSync()) {
        return CircleAvatar(
          radius: radius,
          backgroundImage: FileImage(file),
        );
      }
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppHelpers.getAvatarColor(name),
      child: Text(
        AppHelpers.getInitials(name),
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
