import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import '../models/contact_model.dart';

class PhoneContactService {
  static const _uuid = Uuid();

  // ── Permission ────────────────────────────────────────────────────────────

  static Future<bool> requestPermission() async {
    final status = await Permission.contacts.request();
    return status.isGranted;
  }

  static Future<bool> hasPermission() async {
    return await Permission.contacts.isGranted;
  }

  // ── Fetch ─────────────────────────────────────────────────────────────────

  /// Fetches all contacts from the device phone book.
  /// Requests permission if not already granted.
  /// Returns empty list if permission is denied.
  static Future<List<Contact>> fetchPhoneContacts() async {
    // Request permission here (single place — provider no longer double-calls)
    final status = await Permission.contacts.request();
    if (!status.isGranted) return [];

    final phoneContacts = await fc.FlutterContacts.getContacts(
      withProperties: true,
      withPhoto: false,
    );

    final List<Contact> result = [];

    for (final pc in phoneContacts) {
      try {
        final name = _sanitize(pc.displayName);
        final phones = pc.phones;
        if (name.isEmpty && phones.isEmpty) continue;

        final primaryPhone =
            phones.isNotEmpty ? _sanitize(phones.first.number) : '';
        final secondaryPhone =
            phones.length > 1 ? _sanitize(phones[1].number) : null;

        final emails = pc.emails;
        final rawEmail =
            emails.isNotEmpty ? _sanitize(emails.first.address) : null;
        final email = (rawEmail?.isNotEmpty == true) ? rawEmail : null;

        final addresses = pc.addresses;
        String? address;
        if (addresses.isNotEmpty) {
          final parts = [
            addresses.first.street,
            addresses.first.city,
            addresses.first.state,
            addresses.first.country,
          ].map(_sanitize).where((s) => s.isNotEmpty).toList();
          address = parts.isNotEmpty ? parts.join(', ') : null;
        }

        result.add(Contact(
          id: _uuid.v4(),
          name: name.isNotEmpty ? name : primaryPhone,
          phone: primaryPhone,
          secondaryPhone:
              (secondaryPhone?.isNotEmpty == true) ? secondaryPhone : null,
          email: email,
          address: address,
          category: 'Personal',
          isFavorite: false,
        ));
      } catch (_) {
        // Skip any contact that still fails after sanitisation
        continue;
      }
    }

    return result;
  }

  // ── Sanitise ──────────────────────────────────────────────────────────────

  /// Removes characters that are not well-formed UTF-16:
  ///   • Unpaired surrogate code units (U+D800–U+DFFF)
  ///   • Null bytes
  ///
  /// Strategy: encode to UTF-8 with replacement, then decode back.
  /// This round-trip replaces every ill-formed code unit with U+FFFD and
  /// then we strip those replacement characters too, giving a clean string.
  static String _sanitize(String raw) {
    if (raw.isEmpty) return raw;

    // 1. Replace unpaired surrogates via a UTF-8 round-trip.
    //    utf8.encode throws on surrogates by default, so we use
    //    the 'replace' error mode via a manual scan instead.
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final cu = raw.codeUnitAt(i);

      // High surrogate: must be followed by a low surrogate
      if (cu >= 0xD800 && cu <= 0xDBFF) {
        if (i + 1 < raw.length) {
          final next = raw.codeUnitAt(i + 1);
          if (next >= 0xDC00 && next <= 0xDFFF) {
            // Valid surrogate pair — keep both
            buffer.writeCharCode(cu);
            buffer.writeCharCode(next);
            i++; // skip low surrogate in next iteration
            continue;
          }
        }
        // Unpaired high surrogate — drop it
        continue;
      }

      // Lone low surrogate — drop it
      if (cu >= 0xDC00 && cu <= 0xDFFF) continue;

      // Null byte — drop it
      if (cu == 0x0000) continue;

      buffer.writeCharCode(cu);
    }

    return buffer.toString().trim();
  }
}
