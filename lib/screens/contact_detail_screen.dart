import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/contact_model.dart';
import '../providers/contact_provider.dart';
import '../utils/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/action_button.dart';
import 'add_edit_contact_screen.dart';

class ContactDetailScreen extends StatelessWidget {
  final String contactId;

  const ContactDetailScreen({super.key, required this.contactId});

  @override
  Widget build(BuildContext context) {
    return Consumer<ContactProvider>(
      builder: (context, provider, _) {
        final contact = provider.contacts
            .where((c) => c.id == contactId)
            .firstOrNull;

        if (contact == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Contact not found')),
          );
        }

        return _ContactDetailView(contact: contact);
      },
    );
  }
}

class _ContactDetailView extends StatelessWidget {
  final Contact contact;

  const _ContactDetailView({required this.contact});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categoryColor = AppTheme.getCategoryColor(contact.category);
    final provider = context.read<ContactProvider>();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero header
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor:
                isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
            leading: IconButton(
              icon: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_rounded,
                    color: Colors.white, size: 20),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    contact.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: contact.isFavorite
                        ? AppTheme.accentColor
                        : Colors.white,
                    size: 20,
                  ),
                ),
                onPressed: () => provider.toggleFavorite(contact.id),
              ),
              IconButton(
                icon: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit_rounded,
                      color: Colors.white, size: 20),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AddEditContactScreen(contact: contact),
                  ),
                ),
              ),
              IconButton(
                icon: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.delete_rounded,
                      color: Colors.white, size: 20),
                ),
                onPressed: () => _confirmDelete(context, provider),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Gradient background
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          categoryColor,
                          categoryColor.withOpacity(0.7),
                          AppTheme.primaryColor.withOpacity(0.5),
                        ],
                      ),
                    ),
                  ),
                  // Profile image or avatar
                  if (contact.imagePath != null &&
                      contact.imagePath!.isNotEmpty &&
                      File(contact.imagePath!).existsSync())
                    Positioned.fill(
                      child: Image.file(
                        File(contact.imagePath!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  // Overlay gradient
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.6),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Name & category
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (contact.imagePath == null ||
                            contact.imagePath!.isEmpty)
                          Container(
                            width: 72,
                            height: 72,
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.5),
                                  width: 2),
                            ),
                            child: Center(
                              child: Text(
                                AppHelpers.getInitials(contact.name),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        Text(
                          contact.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            contact.category,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Action buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ActionButton(
                        icon: Icons.call_rounded,
                        label: 'Call',
                        color: const Color(0xFF10B981),
                        onTap: () => AppHelpers.makeCall(contact.phone),
                      ),
                      ActionButton(
                        icon: Icons.message_rounded,
                        label: 'Message',
                        color: AppTheme.primaryColor,
                        onTap: () => AppHelpers.sendSms(contact.phone),
                      ),
                      if (contact.email != null)
                        ActionButton(
                          icon: Icons.email_rounded,
                          label: 'Email',
                          color: const Color(0xFFF59E0B),
                          onTap: () => AppHelpers.sendEmail(contact.email!),
                        ),
                      ActionButton(
                        icon: contact.isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        label: contact.isFavorite ? 'Unfave' : 'Favorite',
                        color: AppTheme.accentColor,
                        onTap: () => provider.toggleFavorite(contact.id),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Contact info card
                  _SectionCard(
                    title: 'Contact Info',
                    children: [
                      _InfoRow(
                        icon: Icons.phone_rounded,
                        label: 'Phone',
                        value: contact.phone,
                        color: const Color(0xFF10B981),
                        onTap: () => AppHelpers.makeCall(contact.phone),
                      ),
                      if (contact.secondaryPhone != null) ...[
                        const Divider(height: 1),
                        _InfoRow(
                          icon: Icons.phone_outlined,
                          label: 'Secondary',
                          value: contact.secondaryPhone!,
                          color: const Color(0xFF10B981),
                          onTap: () =>
                              AppHelpers.makeCall(contact.secondaryPhone!),
                        ),
                      ],
                      if (contact.email != null) ...[
                        const Divider(height: 1),
                        _InfoRow(
                          icon: Icons.email_rounded,
                          label: 'Email',
                          value: contact.email!,
                          color: const Color(0xFFF59E0B),
                          onTap: () => AppHelpers.sendEmail(contact.email!),
                        ),
                      ],
                      if (contact.address != null) ...[
                        const Divider(height: 1),
                        _InfoRow(
                          icon: Icons.location_on_rounded,
                          label: 'Address',
                          value: contact.address!,
                          color: AppTheme.accentColor,
                        ),
                      ],
                    ],
                  ),

                  if (contact.notes != null) ...[
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: 'Notes',
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            contact.notes!,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'Details',
                    children: [
                      _InfoRow(
                        icon: Icons.category_rounded,
                        label: 'Category',
                        value: contact.category,
                        color: categoryColor,
                      ),
                      const Divider(height: 1),
                      _InfoRow(
                        icon: Icons.calendar_today_rounded,
                        label: 'Added',
                        value:
                            '${contact.createdAt.day}/${contact.createdAt.month}/${contact.createdAt.year}',
                        color: AppTheme.primaryColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, ContactProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Contact'),
        content: Text(
            'Are you sure you want to delete ${contact.name}? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.deleteContact(contact.id);
              if (context.mounted) {
                Navigator.pop(context);
                AppHelpers.showSnackBar(context, 'Contact deleted');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                color: color.withOpacity(0.5),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
