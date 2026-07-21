import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../config/routes/route_names.dart';
import '../../controllers/auction_controller.dart';
import '../../providers/auction_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/auction/auction_card.dart';
import '../../widgets/auction/auction_grid_card.dart';
import '../../widgets/common/shimmer_widget.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/error_widget.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  static const List<String> _categories = [
    'Electronics',
    'Art',
    'Collectibles',
    'Fashion',
    'Home & Garden',
    'Sports',
    'Vehicles',
    'Jewelry',
    'Toys',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(auctionControllerProvider.notifier).loadAuctions();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(auctionControllerProvider.notifier).loadMore();
    }
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(auctionControllerProvider.notifier).searchByTitle(query);
    });
  }

  void _showPriceRangeDialog() {
    final minController = TextEditingController(
      text: ref.read(auctionControllerProvider).minPrice?.toString() ?? '',
    );
    final maxController = TextEditingController(
      text: ref.read(auctionControllerProvider).maxPrice?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Price Range'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: minController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Minimum Price',
                prefixText: '\$ ',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: maxController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Maximum Price',
                prefixText: '\$ ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(auctionControllerProvider.notifier).clearPriceRange();
              Navigator.of(context).pop();
            },
            child: const Text('Clear'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final min = double.tryParse(minController.text);
              final max = double.tryParse(maxController.text);
              ref.read(auctionControllerProvider.notifier).setPriceRange(
                    minPrice: min,
                    maxPrice: max,
                  );
              Navigator.of(context).pop();
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auctions = ref.watch(
      auctionControllerProvider.select((s) => s.auctions),
    );
    final isLoading = ref.watch(
      auctionControllerProvider.select((s) => s.isLoading),
    );
    final isLoadingMore = ref.watch(
      auctionControllerProvider.select((s) => s.isLoadingMore),
    );
    final error = ref.watch(
      auctionControllerProvider.select((s) => s.error),
    );
    final viewMode = ref.watch(auctionViewModeProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);
    final currentStatus = ref.watch(
      auctionControllerProvider.select((s) => s.statusFilter),
    );
    final currentCategory = ref.watch(
      auctionControllerProvider.select((s) => s.categoryFilter),
    );
    final minPrice = ref.watch(
      auctionControllerProvider.select((s) => s.minPrice),
    );
    final maxPrice = ref.watch(
      auctionControllerProvider.select((s) => s.maxPrice),
    );
    final hasPriceFilter = minPrice != null || maxPrice != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Auctions'),
        actions: [
          PopupMenuButton<AuctionSortOption>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort by',
            onSelected: (option) =>
                ref.read(auctionControllerProvider.notifier).setSortOption(option),
            itemBuilder: (_) => const [
              PopupMenuItem(value: AuctionSortOption.newest, child: Text('Newest')),
              PopupMenuItem(value: AuctionSortOption.oldest, child: Text('Oldest')),
              PopupMenuItem(value: AuctionSortOption.priceHigh, child: Text('Price: High to Low')),
              PopupMenuItem(value: AuctionSortOption.priceLow, child: Text('Price: Low to High')),
              PopupMenuItem(value: AuctionSortOption.endingSoon, child: Text('Ending Soon')),
            ],
          ),
          IconButton(
            icon: Icon(
              viewMode == AuctionViewMode.grid
                  ? Icons.view_list_outlined
                  : Icons.grid_view_outlined,
            ),
            onPressed: () {
              final newMode = viewMode == AuctionViewMode.grid
                  ? AuctionViewMode.list
                  : AuctionViewMode.grid;
              ref.read(auctionViewModeProvider.notifier).state = newMode;
            },
          ),
          IconButton(
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text(
                unreadCount > 99 ? '99+' : '$unreadCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => context.push(RouteNames.notifications),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push(RouteNames.profile),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search auctions...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchDebounce?.cancel();
                          _searchController.clear();
                          ref.read(auctionControllerProvider.notifier).searchByTitle(null);
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _FilterChip(
                  label: 'All',
                  selected: currentStatus == null,
                  onTap: () =>
                      ref.read(auctionControllerProvider.notifier).setStatusFilter(null),
                ),
                _FilterChip(
                  label: 'Live',
                  selected: currentStatus == 'active',
                  onTap: () =>
                      ref.read(auctionControllerProvider.notifier).setStatusFilter('active'),
                ),
                _FilterChip(
                  label: 'Upcoming',
                  selected: currentStatus == 'pending',
                  onTap: () =>
                      ref.read(auctionControllerProvider.notifier).setStatusFilter('pending'),
                ),
                _FilterChip(
                  label: 'Ended',
                  selected: currentStatus == 'ended',
                  onTap: () =>
                      ref.read(auctionControllerProvider.notifier).setStatusFilter('ended'),
                ),
                _FilterChip(
                  label: 'Completed',
                  selected: currentStatus == 'completed',
                  onTap: () =>
                      ref.read(auctionControllerProvider.notifier).setStatusFilter('completed'),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              children: [
                GestureDetector(
                  onTap: _showPriceRangeDialog,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: hasPriceFilter
                          ? Theme.of(context).colorScheme.secondary
                          : Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: hasPriceFilter
                            ? Theme.of(context).colorScheme.secondary
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.attach_money,
                          size: 16,
                          color: hasPriceFilter
                              ? Theme.of(context).colorScheme.onSecondary
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          hasPriceFilter
                              ? '\$${minPrice?.toInt() ?? 0} - \$${maxPrice?.toInt() ?? '...'}'
                              : 'Price',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: hasPriceFilter ? FontWeight.w600 : FontWeight.w400,
                            color: hasPriceFilter
                                ? Theme.of(context).colorScheme.onSecondary
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ..._categories.map((cat) => _FilterChip(
                      label: cat,
                      selected: currentCategory == cat,
                      onTap: () => ref
                          .read(auctionControllerProvider.notifier)
                          .setCategoryFilter(
                            currentCategory == cat ? null : cat,
                          ),
                    )),
              ],
            ),
          ),
          Expanded(
            child: _buildBody(context, auctions, isLoading, isLoadingMore, error, viewMode),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RouteNames.createAuction),
        icon: const Icon(Icons.add),
        label: const Text('New Auction'),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    List auctions,
    bool isLoading,
    bool isLoadingMore,
    String? error,
    AuctionViewMode viewMode,
  ) {
    if (isLoading && auctions.isEmpty) {
      return AuctionShimmer(isGrid: viewMode == AuctionViewMode.grid);
    }

    if (error != null && auctions.isEmpty) {
      return CustomErrorWidget(
        message: error,
        onRetry: () =>
            ref.read(auctionControllerProvider.notifier).refresh(),
      );
    }

    if (auctions.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.gavel,
        title: 'No auctions available',
        subtitle: 'Create an auction to get started',
        action: ElevatedButton.icon(
          onPressed: () => context.push(RouteNames.createAuction),
          icon: const Icon(Icons.add),
          label: const Text('Create Auction'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async =>
          ref.read(auctionControllerProvider.notifier).refresh(),
      child: viewMode == AuctionViewMode.grid
          ? _buildGrid(context, auctions, isLoadingMore)
          : _buildList(context, auctions, isLoadingMore),
    );
  }

  Widget _buildGrid(BuildContext context, List auctions, bool isLoadingMore) {
    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: auctions.length + (isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == auctions.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }
        return RepaintBoundary(
          child: AuctionGridCard(auction: auctions[index]),
        );
      },
    );
  }

  Widget _buildList(BuildContext context, List auctions, bool isLoadingMore) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: auctions.length + (isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == auctions.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }
        return RepaintBoundary(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AuctionCard(auction: auctions[index]),
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: selected
                ? colorScheme.primary
                : colorScheme.surfaceContainerHighest.withOpacity(0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? colorScheme.primary : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
