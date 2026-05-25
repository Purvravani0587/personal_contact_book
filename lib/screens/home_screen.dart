import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import '../providers/contact_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/category_chip.dart';
import '../widgets/contact_tile.dart';
import '../widgets/empty_state.dart';
import 'add_edit_contact_screen.dart';
import 'contact_detail_screen.dart';
import 'favorites_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _fabController;

  final List<Widget> _screens = const [
    _HomeTab(),
    FavoritesScreen(),
    SearchScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fabController.forward();
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      floatingActionButton: _currentIndex == 0
          ? ScaleTransition(
              scale: _fabController,
              child: FloatingActionButton.extended(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddEditContactScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.person_add_rounded),
                label: const Text(
                  'Add Contact',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                elevation: 4,
              ),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.contacts_rounded,
                  label: 'Contacts',
                  isSelected: _currentIndex == 0,
                  onTap: () => setState(() => _currentIndex = 0),
                ),
                _NavItem(
                  icon: Icons.favorite_rounded,
                  label: 'Favorites',
                  isSelected: _currentIndex == 1,
                  onTap: () => setState(() => _currentIndex = 1),
                ),
                _NavItem(
                  icon: Icons.search_rounded,
                  label: 'Search',
                  isSelected: _currentIndex == 2,
                  onTap: () => setState(() => _currentIndex = 2),
                ),
                _NavItem(
                  icon: Icons.settings_rounded,
                  label: 'Settings',
                  isSelected: _currentIndex == 3,
                  onTap: () => setState(() => _currentIndex = 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor.withOpacity(0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AppTheme.primaryColor
                  : Theme.of(context).brightness == Brightness.dark
                      ? AppTheme.darkSubText
                      : AppTheme.lightSubText,
              size: 24,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? AppTheme.primaryColor
                    : Theme.of(context).brightness == Brightness.dark
                        ? AppTheme.darkSubText
                        : AppTheme.lightSubText,
                fontSize: 11,
                fontWeight:
                    isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Home Tab ──────────────────────────────────────────────────────────────────

class _HomeTab extends StatefulWidget {
  const _HomeTab();

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  final ScrollController _scrollController = ScrollController();

  // Maps each letter key → its scroll offset inside the CustomScrollView.
  // Populated lazily when the user taps an index letter.
  final Map<String, GlobalKey> _letterKeys = {};

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Scrolls to the section for [letter].
  void _scrollToLetter(String letter, Map<String, List<dynamic>> grouped) {
    final key = _letterKeys[letter];
    if (key == null) return;
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      alignment: 0.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<ContactProvider>();
    final categoryCounts = provider.categoryCounts;

    // Build flat list: [header, contact, contact, header, contact, ...]
    final grouped = provider.groupedContacts;
    final letters = grouped.keys.toList();

    // Ensure a GlobalKey exists for every letter header
    for (final l in letters) {
      _letterKeys.putIfAbsent(l, () => GlobalKey());
    }

    // Flatten into a single index list for SliverList
    // Each item is either a String (header) or a Contact
    final flatItems = <dynamic>[];
    for (final letter in letters) {
      flatItems.add(letter); // section header
      flatItems.addAll(grouped[letter]!);
    }

    return SafeArea(
      child: Stack(
        children: [
          // ── Main scrollable content ──────────────────────────────────────
          CustomScrollView(
            controller: _scrollController,
            cacheExtent: 500,
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ContactBook',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                            ),
                            Text(
                              '${provider.totalContacts} contacts',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      _ImportPhoneButton(isDark: isDark),
                      const SizedBox(width: 8),
                      Consumer<ThemeProvider>(
                        builder: (_, themeProvider, __) => GestureDetector(
                          onTap: themeProvider.toggleTheme,
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppTheme.darkCard
                                  : AppTheme.lightCard,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: Icon(
                              isDark
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_rounded,
                              color: isDark
                                  ? Colors.amber
                                  : AppTheme.primaryColor,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Stats cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.people_rounded,
                          label: 'Total',
                          value: '${provider.totalContacts}',
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.favorite_rounded,
                          label: 'Favorites',
                          value: '${provider.totalFavorites}',
                          color: AppTheme.accentColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.category_rounded,
                          label: 'Categories',
                          value: '${categoryCounts.length}',
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Category filter
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 0, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Filter by Category',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            CategoryChip(
                              label: 'All',
                              isSelected: provider.selectedCategory == 'All',
                              onTap: () => provider.setCategory('All'),
                              count: provider.totalContacts,
                            ),
                            const SizedBox(width: 8),
                            ...AppConstants.categories.map((cat) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: CategoryChip(
                                    label: cat,
                                    isSelected:
                                        provider.selectedCategory == cat,
                                    onTap: () => provider.setCategory(cat),
                                    count: categoryCounts[cat],
                                  ),
                                )),
                            const SizedBox(width: 12),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Sort row
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${provider.filteredContacts.length} contacts',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      PopupMenuButton<SortOrder>(
                        onSelected: provider.setSortOrder,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        child: Row(
                          children: [
                            Icon(Icons.sort_rounded,
                                size: 18, color: AppTheme.primaryColor),
                            const SizedBox(width: 4),
                            Text(
                              'Sort',
                              style: TextStyle(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: SortOrder.nameAsc,
                            child: Text('Name (A–Z)'),
                          ),
                          const PopupMenuItem(
                            value: SortOrder.nameDesc,
                            child: Text('Name (Z–A)'),
                          ),
                          const PopupMenuItem(
                            value: SortOrder.recentlyAdded,
                            child: Text('Recently Added'),
                          ),
                          const PopupMenuItem(
                            value: SortOrder.category,
                            child: Text('Category'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ── Contact list (virtual / lazy) ──────────────────────────
              if (provider.isLoading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (flatItems.isEmpty)
                SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.person_search_rounded,
                    title: 'No contacts yet',
                    subtitle:
                        'Tap the button below to add your first contact',
                    actionLabel: 'Add Contact',
                    onAction: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AddEditContactScreen()),
                    ),
                  ),
                )
              else
                SliverPadding(
                  // Right padding leaves room for the A-Z index bar
                  padding:
                      const EdgeInsets.only(bottom: 100, right: 28),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = flatItems[index];

                        // ── Section header ──────────────────────────────
                        if (item is String) {
                          return _SectionHeader(
                            key: _letterKeys[item],
                            letter: item,
                          );
                        }

                        // ── Contact tile (lazy, only animate first 20) ──
                        final contact = item;
                        final contactIndex =
                            provider.filteredContacts.indexOf(contact);
                        final animate = contactIndex < 20;

                        final tile = ContactTile(
                          contact: contact,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ContactDetailScreen(
                                  contactId: contact.id),
                            ),
                          ),
                          onFavoriteToggle: () =>
                              provider.toggleFavorite(contact.id),
                        );

                        if (!animate) return tile;

                        return AnimationConfiguration.staggeredList(
                          position: contactIndex,
                          duration: const Duration(milliseconds: 300),
                          child: SlideAnimation(
                            verticalOffset: 24,
                            child: FadeInAnimation(child: tile),
                          ),
                        );
                      },
                      childCount: flatItems.length,
                      // Hint Flutter about approximate item height for
                      // better scroll physics estimation
                      addAutomaticKeepAlives: false,
                      addRepaintBoundaries: true,
                    ),
                  ),
                ),
            ],
          ),

          // ── A–Z index bar (right side) ───────────────────────────────────
          if (!provider.isLoading && letters.isNotEmpty)
            Positioned(
              right: 4,
              top: 0,
              bottom: 0,
              child: _AlphabetIndexBar(
                letters: letters,
                onLetterTap: (l) => _scrollToLetter(l, grouped),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Section Header (A, B, C …) ────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String letter;
  const _SectionHeader({super.key, required this.letter});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              letter,
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Divider(
              color: isDark
                  ? Colors.white.withOpacity(0.08)
                  : Colors.black.withOpacity(0.07),
              thickness: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// ── A–Z Alphabet Index Bar ────────────────────────────────────────────────────

class _AlphabetIndexBar extends StatefulWidget {
  final List<String> letters;
  final ValueChanged<String> onLetterTap;

  const _AlphabetIndexBar({
    required this.letters,
    required this.onLetterTap,
  });

  @override
  State<_AlphabetIndexBar> createState() => _AlphabetIndexBarState();
}

class _AlphabetIndexBarState extends State<_AlphabetIndexBar> {
  String? _active;

  void _handleDrag(Offset localPos, double barHeight) {
    if (widget.letters.isEmpty) return;
    final fraction = (localPos.dy / barHeight).clamp(0.0, 1.0);
    final idx = (fraction * (widget.letters.length - 1)).round();
    final letter = widget.letters[idx];
    if (letter != _active) {
      setState(() => _active = letter);
      widget.onLetterTap(letter);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final barHeight = constraints.maxHeight;
        return GestureDetector(
          onTapDown: (d) => _handleDrag(d.localPosition, barHeight),
          onVerticalDragUpdate: (d) =>
              _handleDrag(d.localPosition, barHeight),
          onVerticalDragEnd: (_) => setState(() => _active = null),
          onTapUp: (_) => setState(() => _active = null),
          child: Container(
            width: 22,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: widget.letters.map((l) {
                final isActive = l == _active;
                return Expanded(
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: isActive ? 22 : 16,
                      height: isActive ? 22 : 16,
                      decoration: isActive
                          ? BoxDecoration(
                              color: AppTheme.primaryColor,
                              shape: BoxShape.circle,
                            )
                          : null,
                      alignment: Alignment.center,
                      child: Text(
                        l,
                        style: TextStyle(
                          fontSize: isActive ? 11 : 10,
                          fontWeight: isActive
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: isActive
                              ? Colors.white
                              : AppTheme.primaryColor,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}

// ── Stat Card ─────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

// ── Import from Phone Button ──────────────────────────────────────────────────

class _ImportPhoneButton extends StatefulWidget {
  final bool isDark;
  const _ImportPhoneButton({required this.isDark});

  @override
  State<_ImportPhoneButton> createState() => _ImportPhoneButtonState();
}

class _ImportPhoneButtonState extends State<_ImportPhoneButton> {
  bool _loading = false;

  Future<void> _import() async {
    setState(() => _loading = true);
    final provider = context.read<ContactProvider>();
    final result = await provider.importFromPhone();
    if (!mounted) return;
    setState(() => _loading = false);

    if (result.denied) {
      _showSnack(
        context,
        'Contacts permission denied. Please allow it in Settings.',
        isError: true,
      );
      return;
    }

    if (result.phoneCount == 0) {
      _showSnack(context, 'No contacts found on your phone.');
    } else if (result.count == 0) {
      _showSnack(
          context, 'All ${result.phoneCount} contacts already imported.');
    } else {
      _showSnack(
          context, '${result.count} of ${result.phoneCount} contacts imported.');
    }
  }

  void _showSnack(BuildContext ctx, String msg, {bool isError = false}) {
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade700 : AppTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _loading ? null : _import,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: widget.isDark ? AppTheme.darkCard : AppTheme.lightCard,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
            ),
          ],
        ),
        child: _loading
            ? Padding(
                padding: const EdgeInsets.all(12),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.primaryColor,
                ),
              )
            : Icon(
                Icons.sim_card_download_rounded,
                color: AppTheme.primaryColor,
                size: 22,
              ),
      ),
    );
  }
}
