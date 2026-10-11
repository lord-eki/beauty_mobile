import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/discovery_providers.dart';
import '../widgets/discovery_widgets.dart';
import '../widgets/listing_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialCategoryId});
  final String? initialCategoryId;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchCtrl = TextEditingController();
  String? _selectedCategoryId;

  // Debounce timer — waits 400ms after typing stops before searching
  // This prevents one API call per keystroke
  DateTime _lastTyped = DateTime.now();

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.initialCategoryId;
    // Trigger initial search on mount
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(searchNotifierProvider.notifier)
          .search(categoryId: _selectedCategoryId);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _lastTyped = DateTime.now();
    final typed = _lastTyped;
    // Wait 400ms then search if no new character was typed
    Future.delayed(const Duration(milliseconds: 400), () {
      if (_lastTyped == typed && mounted) {
        ref
            .read(searchNotifierProvider.notifier)
            .search(
              query: query.trim().isEmpty ? null : query.trim(),
              categoryId: _selectedCategoryId,
            );
      }
    });
  }

  void _onCategorySelected(String? categoryId) {
    setState(() => _selectedCategoryId = categoryId);
    ref
        .read(searchNotifierProvider.notifier)
        .search(
          query: _searchCtrl.text.trim().isEmpty
              ? null
              : _searchCtrl.text.trim(),
          categoryId: categoryId,
        );
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchNotifierProvider);
    final categories = ref.watch(categoriesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchCtrl,
          onChanged: _onQueryChanged,
          autofocus: widget.initialCategoryId == null,
          decoration: InputDecoration(
            hintText: 'Search services, salons...',
            filled: false,
            border: InputBorder.none,
            hintStyle: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          style: theme.textTheme.bodyLarge,
        ),
        actions: [
          const ViewModeToggle(),
          const SizedBox(width: 4),
          if (_searchCtrl.text.isNotEmpty)
            IconButton(
              icon: const Icon(Ionicons.close_circle_outline),
              onPressed: () {
                _searchCtrl.clear();
                _onQueryChanged('');
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Category filter chips ──────────────────────────────────────
          categories.maybeWhen(
            data: (cats) => SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                itemCount: cats.length + 1, // +1 for "All" chip
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  if (i == 0) {
                    return GestureDetector(
                      onTap: () => _onCategorySelected(null),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _selectedCategoryId == null
                              ? theme.colorScheme.primary
                              : theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'All',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _selectedCategoryId == null
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }
                  final cat = cats[i - 1];
                  return CategoryChip(
                    category: cat,
                    isSelected: _selectedCategoryId == cat.id,
                    onTap: () => _onCategorySelected(cat.id),
                  );
                },
              ),
            ),
            orElse: () => const SizedBox.shrink(),
          ),

          const Divider(height: 1),

          // ── Results ────────────────────────────────────────────────────
          Expanded(
            child: Builder(
              builder: (_) {
                // Loading state — show shimmer grid
                if (searchState.isLoading) {
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: 3,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (_, _) => const ShimmerCard(height: 320),
                  );
                }

                // Error state
                if (searchState.failure != null &&
                    searchState.results.isEmpty) {
                  return ErrorRetryWidget(
                    message: searchState.failure!.message,
                    onRetry: () =>
                        ref.read(searchNotifierProvider.notifier).refresh(),
                  );
                }

                // Empty state
                if (searchState.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Ionicons.search_circle_sharp,
                          size: 48,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No results found',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try a different search or category',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Results grid with infinite scroll
                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(searchNotifierProvider.notifier).refresh(),
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.all(16),
                        sliver: SliverListings(
                          items: searchState.results,
                          mode: ref.watch(listingViewModeProvider),
                          onTap: (l) => openListing(context, l),
                        ),
                      ),
                      if (searchState.hasNextPage)
                        SliverToBoxAdapter(
                          child: _LoadMore(
                            onVisible: () => ref
                                .read(searchNotifierProvider.notifier)
                                .loadMore(),
                          ),
                        ),
                      const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


/// Sits at the end of the results; when it scrolls into view it asks for the
/// next page.
class _LoadMore extends StatefulWidget {
  const _LoadMore({required this.onVisible});

  final VoidCallback onVisible;

  @override
  State<_LoadMore> createState() => _LoadMoreState();
}

class _LoadMoreState extends State<_LoadMore> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onVisible());
  }

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: ShimmerCard(height: 100),
      );
}