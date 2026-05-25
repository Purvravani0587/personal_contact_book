import 'package:flutter/foundation.dart';
import '../models/contact_model.dart';
import '../services/contact_service.dart';
import '../services/phone_contact_service.dart';

enum SortOrder { nameAsc, nameDesc, recentlyAdded, category }

class ContactProvider extends ChangeNotifier {
  List<Contact> _contacts = [];
  List<Contact> _searchResults = [];
  String _searchQuery = '';
  String _selectedCategory = 'All';
  SortOrder _sortOrder = SortOrder.nameAsc;
  bool _isLoading = false;

  // ── Getters ───────────────────────────────────────────────────────────────

  List<Contact> get contacts => _contacts;
  List<Contact> get searchResults => _searchResults;
  List<Contact> get favorites =>
      _contacts.where((c) => c.isFavorite).toList();
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  SortOrder get sortOrder => _sortOrder;
  bool get isLoading => _isLoading;

  List<Contact> get filteredContacts {
    List<Contact> list = _searchQuery.isNotEmpty ? _searchResults : _contacts;
    if (_selectedCategory != 'All') {
      list = list.where((c) => c.category == _selectedCategory).toList();
    }
    return _applySorting(list);
  }

  Map<String, int> get categoryCounts => ContactService.getCategoryCounts();
  int get totalContacts => ContactService.totalContacts;
  int get totalFavorites => ContactService.totalFavorites;

  // ── Init ──────────────────────────────────────────────────────────────────

  Future<void> loadContacts() async {
    _isLoading = true;
    notifyListeners();
    _contacts = ContactService.getAllContacts();
    _isLoading = false;
    notifyListeners();
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────

  Future<void> addContact(Contact contact) async {
    await ContactService.addContact(contact);
    await loadContacts();
  }

  Future<void> updateContact(Contact contact) async {
    await ContactService.updateContact(contact);
    await loadContacts();
  }

  Future<void> deleteContact(String id) async {
    await ContactService.deleteContact(id);
    await loadContacts();
  }

  Future<void> toggleFavorite(String id) async {
    await ContactService.toggleFavorite(id);
    await loadContacts();
  }

  // ── Search ────────────────────────────────────────────────────────────────

  void search(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _searchResults = [];
    } else {
      _searchResults = ContactService.searchContacts(query);
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _searchResults = [];
    notifyListeners();
  }

  // ── Filter & Sort ─────────────────────────────────────────────────────────

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSortOrder(SortOrder order) {
    _sortOrder = order;
    notifyListeners();
  }

  List<Contact> _applySorting(List<Contact> list) {
    final sorted = List<Contact>.from(list);
    switch (_sortOrder) {
      case SortOrder.nameAsc:
        sorted.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case SortOrder.nameDesc:
        sorted.sort(
            (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
        break;
      case SortOrder.recentlyAdded:
        sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case SortOrder.category:
        sorted.sort((a, b) => a.category.compareTo(b.category));
        break;
    }
    return sorted;
  }

  // ── Import / Export ───────────────────────────────────────────────────────

  Future<String> exportContacts() async {
    return ContactService.exportContacts();
  }

  Future<int> importContacts(String filePath) async {
    final count = await ContactService.importContacts(filePath);
    await loadContacts();
    return count;
  }

  // ── Import from Phone ─────────────────────────────────────────────────────

  /// Returns the count of newly imported contacts (duplicates skipped).
  Future<ImportResult> importFromPhone() async {
    // Permission is handled inside fetchPhoneContacts — no double-check here.
    final phoneContacts = await PhoneContactService.fetchPhoneContacts();

    // fetchPhoneContacts returns [] on permission denied OR genuinely empty.
    // Ask the service directly whether permission was granted.
    if (phoneContacts.isEmpty) {
      final hasPermission = await PhoneContactService.hasPermission();
      if (!hasPermission) {
        return ImportResult(
            success: false, count: 0, phoneCount: 0, denied: true);
      }
      return ImportResult(
          success: true, count: 0, phoneCount: 0, denied: false);
    }

    // Deduplicate: skip contacts whose phone number already exists in Hive
    final existingPhones = _contacts.map((c) => _normalise(c.phone)).toSet();

    int added = 0;
    for (final contact in phoneContacts) {
      final norm = _normalise(contact.phone);
      if (norm.isNotEmpty && existingPhones.contains(norm)) continue;
      await ContactService.addContact(contact);
      existingPhones.add(norm);
      added++;
    }

    await loadContacts();
    return ImportResult(
        success: true,
        count: added,
        phoneCount: phoneContacts.length,
        denied: false);
  }

  /// Strips non-digit characters for phone comparison.
  String _normalise(String phone) =>
      phone.replaceAll(RegExp(r'\D'), '');

  // ── Grouped contacts (for alphabetical list) ──────────────────────────────

  Map<String, List<Contact>> get groupedContacts {
    final map = <String, List<Contact>>{};
    for (final contact in filteredContacts) {
      final key = contact.name.isEmpty
          ? '#'
          : contact.name[0].toUpperCase();
      final letter = RegExp(r'[A-Z]').hasMatch(key) ? key : '#';
      map.putIfAbsent(letter, () => []).add(contact);
    }
    return Map.fromEntries(
      map.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }
}

/// Result object returned by [ContactProvider.importFromPhone].
class ImportResult {
  final bool success;
  final int count;       // newly added contacts
  final int phoneCount;  // total fetched from phone
  final bool denied;

  const ImportResult({
    required this.success,
    required this.count,
    required this.phoneCount,
    required this.denied,
  });
}
