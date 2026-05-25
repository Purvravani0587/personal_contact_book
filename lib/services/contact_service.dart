import 'dart:convert';
import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import '../models/contact_model.dart';
import '../utils/constants.dart';

class ContactService {
  static Box<Contact>? _box;

  static Future<void> init() async {
    _box = await Hive.openBox<Contact>(AppConstants.contactsBox);
  }

  static Box<Contact> get box {
    if (_box == null || !_box!.isOpen) {
      throw Exception('Contacts box is not open. Call init() first.');
    }
    return _box!;
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────

  static Future<void> addContact(Contact contact) async {
    await box.put(contact.id, contact);
  }

  static Future<void> updateContact(Contact contact) async {
    await box.put(contact.id, contact);
  }

  static Future<void> deleteContact(String id) async {
    await box.delete(id);
  }

  static List<Contact> getAllContacts() {
    return box.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  static Contact? getContact(String id) {
    return box.get(id);
  }

  // ── Favorites ─────────────────────────────────────────────────────────────

  static List<Contact> getFavorites() {
    return box.values.where((c) => c.isFavorite).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  static Future<void> toggleFavorite(String id) async {
    final contact = box.get(id);
    if (contact != null) {
      contact.isFavorite = !contact.isFavorite;
      await contact.save();
    }
  }

  // ── Search ────────────────────────────────────────────────────────────────

  static List<Contact> searchContacts(String query) {
    if (query.isEmpty) return getAllContacts();
    final q = query.toLowerCase();
    return box.values
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.phone.contains(q) ||
            (c.email?.toLowerCase().contains(q) ?? false) ||
            (c.address?.toLowerCase().contains(q) ?? false))
        .toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  // ── Category ──────────────────────────────────────────────────────────────

  static List<Contact> getByCategory(String category) {
    return box.values.where((c) => c.category == category).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  static Map<String, int> getCategoryCounts() {
    final counts = <String, int>{};
    for (final c in box.values) {
      counts[c.category] = (counts[c.category] ?? 0) + 1;
    }
    return counts;
  }

  // ── Import / Export ───────────────────────────────────────────────────────

  static Future<String> exportContacts() async {
    final contacts = getAllContacts().map((c) => c.toJson()).toList();
    final json = jsonEncode(contacts);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/contacts_export.json');
    await file.writeAsString(json);
    return file.path;
  }

  static Future<int> importContacts(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) return 0;
    final json = await file.readAsString();
    final List<dynamic> list = jsonDecode(json) as List<dynamic>;
    int count = 0;
    for (final item in list) {
      final contact = Contact.fromJson(item as Map<String, dynamic>);
      await addContact(contact);
      count++;
    }
    return count;
  }

  // ── Stats ─────────────────────────────────────────────────────────────────

  static int get totalContacts => box.length;
  static int get totalFavorites => box.values.where((c) => c.isFavorite).length;
}
