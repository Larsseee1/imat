import 'package:api_test/app_theme.dart';
import 'package:api_test/model/category_config.dart';
import 'package:api_test/model/imat/product.dart';
import 'package:api_test/model/imat/shopping_item.dart';
import 'package:api_test/model/imat_data_handler.dart';
import 'package:api_test/pages/account_view.dart';
import 'package:api_test/pages/checkout_view.dart';
import 'package:api_test/pages/history_view.dart';
import 'package:api_test/widgets/favorites_panel.dart';
import 'package:api_test/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  String _selectedCategoryId = 'home';
  String? _selectedSubcategoryId;
  String _searchTerm = '';
  bool _showFavorites = false;
  bool _showCartPreview = false;

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Product filtering ──────────────────────────────────────────────────────
  List<Product> _filteredProducts(ImatDataHandler iMat) {
    if (_searchTerm.isNotEmpty) {
      return iMat.findProducts(_searchTerm);
    }
    if (_selectedCategoryId == 'home') {
      return iMat.products;
    }

    final group = categoryGroups.firstWhere(
      (g) => g.id == _selectedCategoryId,
      orElse: () => categoryGroups[0],
    );

    if (_selectedSubcategoryId != null) {
      final sub = group.subcategories.firstWhere(
        (s) => s.id == _selectedSubcategoryId,
        orElse: () => group.subcategories[0],
      );
      return sub.productCategories
          .expand((cat) => iMat.findProductsByCategory(cat))
          .toList();
    }

    return group.allProductCategories
        .expand((cat) => iMat.findProductsByCategory(cat))
        .toList();
  }

  void _selectCategory(String id) {
    setState(() {
      _selectedCategoryId = id;
      _selectedSubcategoryId = null;
      _searchTerm = '';
      _searchController.clear();
    });
  }

  void _handleSearch(String value) {
    setState(() {
      _searchTerm = value;
      if (value.isNotEmpty) {
        _selectedCategoryId = 'home';
        _selectedSubcategoryId = null;
      }
    });
  }

  String get _headerTitle {
    if (_searchTerm.isNotEmpty) return 'Sökresultat för "$_searchTerm"';
    if (_selectedCategoryId == 'home') return 'Alla produkter';
    final group = categoryGroups.firstWhere(
      (g) => g.id == _selectedCategoryId,
      orElse: () => categoryGroups[0],
    );
    if (_selectedSubcategoryId != null) {
      final sub = group.subcategories.firstWhere(
        (s) => s.id == _selectedSubcategoryId,
        orElse: () => group.subcategories[0],
      );
      return '${group.name} — ${sub.name}';
    }
    return group.name;
  }

  List<SubCategoryConfig> get _currentSubcategories {
    if (_selectedCategoryId == 'home') return [];
    try {
      return categoryGroups
          .firstWhere((g) => g.id == _selectedCategoryId)
          .subcategories;
    } catch (_) {
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final iMat = context.watch<ImatDataHandler>();

    // Show loading spinner while data is fetched from the API
    if (iMat.products.isEmpty) {
      return const Scaffold(
        backgroundColor: AppTheme.bg,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppTheme.header),
              SizedBox(height: 24),
              Text(
                'Laddar iMat…',
                style: TextStyle(fontSize: 20, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    final filteredProducts = _filteredProducts(iMat);
    final cartItems = iMat.getShoppingCart().items;
    final totalItems = cartItems.fold<int>(
      0,
      (sum, item) => sum + item.amount.toInt(),
    );
    final favCount = iMat.favorites.length;
    final customer = iMat.getCustomer();
    final hasCustomer = customer.firstName.isNotEmpty;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Stack(
        children: [
          // ── Main layout ──────────────────────────────────────────────────
          Column(
            children: [
              // ── Header bar ────────────────────────────────────────────────
              _HeaderBar(
                searchController: _searchController,
                searchTerm: _searchTerm,
                totalCartItems: totalItems,
                cartItems: cartItems,
                favCount: favCount,
                hasCustomer: hasCustomer,
                customerFirstName: customer.firstName,
                onLogoTap: () => _selectCategory('home'),
                onSearch: _handleSearch,
                onFavoritesTap: () =>
                    setState(() => _showFavorites = !_showFavorites),
                onCartTap: totalItems > 0
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CheckoutView(),
                          ),
                        )
                    : null,
                onProfileTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AccountView()),
                ),
                onHistoryTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryView()),
                ),
                showCartPreview: _showCartPreview,
                onCartHoverEnter: () =>
                    setState(() => _showCartPreview = true),
                onCartHoverExit: () =>
                    setState(() => _showCartPreview = false),
                iMat: iMat,
              ),

              // ── Body: sidebar + content ───────────────────────────────────
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category sidebar
                    _CategorySidebar(
                      selectedId: _selectedCategoryId,
                      onSelect: _selectCategory,
                    ),

                    // Main content area
                    Expanded(
                      child: _MainContent(
                        headerTitle: _headerTitle,
                        selectedCategoryId: _selectedCategoryId,
                        selectedSubcategoryId: _selectedSubcategoryId,
                        subcategories: _currentSubcategories,
                        products: filteredProducts,
                        searchTerm: _searchTerm,
                        onSubcategoryTap: (id) => setState(() {
                          _selectedSubcategoryId =
                              _selectedSubcategoryId == id ? null : id;
                        }),
                        onClearSubcategory: () => setState(
                          () => _selectedSubcategoryId = null,
                        ),
                        headerGroupName: _selectedCategoryId != 'home'
                            ? categoryGroups
                                .firstWhere(
                                  (g) => g.id == _selectedCategoryId,
                                  orElse: () => categoryGroups[0],
                                )
                                .name
                            : '',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ── Favorites overlay ────────────────────────────────────────────
          if (_showFavorites)
            Positioned.fill(
              child: FavoritesPanel(
                onClose: () => setState(() => _showFavorites = false),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header bar
// ─────────────────────────────────────────────────────────────────────────────
class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.searchController,
    required this.searchTerm,
    required this.totalCartItems,
    required this.cartItems,
    required this.favCount,
    required this.hasCustomer,
    required this.customerFirstName,
    required this.onLogoTap,
    required this.onSearch,
    required this.onFavoritesTap,
    required this.onCartTap,
    required this.onProfileTap,
    required this.onHistoryTap,
    required this.showCartPreview,
    required this.onCartHoverEnter,
    required this.onCartHoverExit,
    required this.iMat,
  });

  final TextEditingController searchController;
  final String searchTerm;
  final int totalCartItems;
  final List<ShoppingItem> cartItems;
  final int favCount;
  final bool hasCustomer;
  final String customerFirstName;
  final VoidCallback onLogoTap;
  final ValueChanged<String> onSearch;
  final VoidCallback onFavoritesTap;
  final VoidCallback? onCartTap;
  final VoidCallback onProfileTap;
  final VoidCallback onHistoryTap;
  final bool showCartPreview;
  final VoidCallback onCartHoverEnter;
  final VoidCallback onCartHoverExit;
  final ImatDataHandler iMat;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.header,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          // Logo
          GestureDetector(
            onTap: onLogoTap,
            child: const Text('iMat', style: AppTheme.logoStyle),
          ),
          const SizedBox(width: 20),

          // Search bar
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: TextField(
                controller: searchController,
                onChanged: onSearch,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppTheme.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: 'Sök efter produkter…',
                  hintStyle: TextStyle(color: AppTheme.textMuted, fontSize: 15),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppTheme.textMuted,
                    size: 22,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // History button
          _HeaderBtn(
            onTap: onHistoryTap,
            icon: Icons.history,
            label: 'Historik',
            highlighted: false,
          ),
          const SizedBox(width: 8),

          // Favorites button
          _HeaderBtn(
            onTap: onFavoritesTap,
            icon: Icons.favorite,
            label: 'Favoriter',
            badge: favCount > 0 ? '$favCount' : null,
            highlighted: favCount > 0,
            highlightColor: AppTheme.roseLight,
            highlightTextColor: AppTheme.rose,
            badgeColor: AppTheme.rose,
          ),
          const SizedBox(width: 8),

          // Cart / Kassa button
          _CartButton(
            totalItems: totalCartItems,
            cartItems: cartItems,
            onTap: onCartTap,
            onHoverEnter: onCartHoverEnter,
            onHoverExit: onCartHoverExit,
            showPreview: showCartPreview,
            iMat: iMat,
          ),
          const SizedBox(width: 8),

          // Profile button
          _HeaderBtn(
            onTap: onProfileTap,
            icon: Icons.person,
            label: hasCustomer ? customerFirstName.split(' ').first : 'Mitt konto',
            highlighted: hasCustomer,
          ),
        ],
      ),
    );
  }
}

class _HeaderBtn extends StatelessWidget {
  const _HeaderBtn({
    required this.onTap,
    required this.icon,
    required this.label,
    this.badge,
    this.highlighted = false,
    this.highlightColor = AppTheme.card,
    this.highlightTextColor = AppTheme.textPrimary,
    this.badgeColor = AppTheme.rose,
  });

  final VoidCallback onTap;
  final IconData icon;
  final String label;
  final String? badge;
  final bool highlighted;
  final Color highlightColor;
  final Color highlightTextColor;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: highlighted ? highlightColor : AppTheme.card,
          borderRadius: BorderRadius.circular(10),
          border: highlighted
              ? Border.all(color: highlightTextColor, width: 1.5)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: highlighted ? highlightTextColor : AppTheme.textPrimary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: highlighted ? highlightTextColor : AppTheme.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton({
    required this.totalItems,
    required this.cartItems,
    required this.onTap,
    required this.onHoverEnter,
    required this.onHoverExit,
    required this.showPreview,
    required this.iMat,
  });

  final int totalItems;
  final List<ShoppingItem> cartItems;
  final VoidCallback? onTap;
  final VoidCallback onHoverEnter;
  final VoidCallback onHoverExit;
  final bool showPreview;
  final ImatDataHandler iMat;

  @override
  Widget build(BuildContext context) {
    final hasItems = totalItems > 0;
    final total = cartItems.fold<double>(
      0,
      (s, i) => s + i.product.price * i.amount,
    );

    return MouseRegion(
      onEnter: (_) { if (hasItems) onHoverEnter(); },
      onExit: (_) => onHoverExit(),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: hasItems
                    ? AppTheme.card
                    : Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_cart,
                    size: 22,
                    color: hasItems
                        ? AppTheme.textPrimary
                        : Colors.white.withOpacity(0.6),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Kassa',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: hasItems
                          ? AppTheme.textPrimary
                          : Colors.white.withOpacity(0.6),
                    ),
                  ),
                  if (hasItems) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.rose,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$totalItems',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Cart hover preview
          if (showPreview && hasItems)
            Positioned(
              top: 48,
              right: 0,
              child: MouseRegion(
                onEnter: (_) => onHoverEnter(),
                onExit: (_) => onHoverExit(),
                child: Material(
                  elevation: 12,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 360,
                    constraints: const BoxConstraints(maxHeight: 480),
                    decoration: BoxDecoration(
                      color: AppTheme.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.border, width: 1.5),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                          child: Text(
                            'Din varukorg',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        const Divider(height: 1, color: AppTheme.border),
                        Flexible(
                          child: ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.all(16),
                            itemCount: cartItems.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) {
                              final item = cartItems[i];
                              return Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: SizedBox(
                                      width: 48,
                                      height: 48,
                                      child: iMat.getImage(item.product),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.product.name,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          '${item.amount.toInt()} × ${item.product.price.toStringAsFixed(2)} kr',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${(item.product.price * item.amount).toStringAsFixed(2)} kr',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        const Divider(height: 1, color: AppTheme.border),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Totalt:',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              Text(
                                '${total.toStringAsFixed(2)} kr',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Category sidebar
// ─────────────────────────────────────────────────────────────────────────────
class _CategorySidebar extends StatelessWidget {
  const _CategorySidebar({
    required this.selectedId,
    required this.onSelect,
  });

  final String selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: AppTheme.sidebar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Kategorier',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.header,
                fontFamily: 'Georgia',
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              children: [
                _SidebarItem(
                  id: 'home',
                  name: 'Hem',
                  icon: '🏠',
                  selected: selectedId == 'home',
                  onTap: () => onSelect('home'),
                ),
                ...categoryGroups.map(
                  (g) => _SidebarItem(
                    id: g.id,
                    name: g.name,
                    icon: g.icon,
                    selected: selectedId == g.id,
                    onTap: () => onSelect(g.id),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String id;
  final String name;
  final String icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppTheme.sidebarAct : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppTheme.header.withOpacity(0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.normal,
                  color: selected ? AppTheme.header : AppTheme.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Main content area (banner + subcategory tiles + product grid)
// ─────────────────────────────────────────────────────────────────────────────
class _MainContent extends StatelessWidget {
  const _MainContent({
    required this.headerTitle,
    required this.selectedCategoryId,
    required this.selectedSubcategoryId,
    required this.subcategories,
    required this.products,
    required this.searchTerm,
    required this.onSubcategoryTap,
    required this.onClearSubcategory,
    required this.headerGroupName,
  });

  final String headerTitle;
  final String selectedCategoryId;
  final String? selectedSubcategoryId;
  final List<SubCategoryConfig> subcategories;
  final List<Product> products;
  final String searchTerm;
  final ValueChanged<String> onSubcategoryTap;
  final VoidCallback onClearSubcategory;
  final String headerGroupName;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Blue banner ────────────────────────────────────────────────────
        Container(
          width: double.infinity,
          color: AppTheme.header,
          padding: const EdgeInsets.fromLTRB(28, 20, 28, 20),
          child: Text(
            headerTitle,
            style: const TextStyle(
              fontSize: 26,
              color: Colors.white,
              fontFamily: 'Georgia',
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        // ── Subcategory tiles ──────────────────────────────────────────────
        if (selectedCategoryId != 'home' &&
            searchTerm.isEmpty &&
            subcategories.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisExtent: 100,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: subcategories.length,
                  itemBuilder: (_, i) {
                    final sub = subcategories[i];
                    final isSelected = selectedSubcategoryId == sub.id;
                    return GestureDetector(
                      onTap: () => onSubcategoryTap(sub.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [sub.gradientStart, sub.gradientEnd],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: isSelected
                              ? Border.all(
                                  color: AppTheme.header,
                                  width: 3,
                                )
                              : null,
                          boxShadow: [
                            BoxShadow(
                              color: sub.gradientEnd.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Opacity(
                          opacity: selectedSubcategoryId != null &&
                                  !isSelected
                              ? 0.7
                              : 1.0,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  sub.icon,
                                  style: const TextStyle(fontSize: 28),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  sub.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    shadows: [
                                      Shadow(
                                        blurRadius: 4,
                                        color: Colors.black38,
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                if (selectedSubcategoryId != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: GestureDetector(
                      onTap: onClearSubcategory,
                      child: Text(
                        '← Visa alla i $headerGroupName',
                        style: const TextStyle(
                          color: AppTheme.header,
                          fontSize: 15,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

        // ── Product grid ───────────────────────────────────────────────────
        Expanded(
          child: products.isEmpty
              ? _EmptyProducts(searchTerm: searchTerm)
              : GridView.builder(
                  padding: const EdgeInsets.all(24),
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisExtent: 300,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: products.length,
                  itemBuilder: (_, i) =>
                      ProductCard(product: products[i]),
                ),
        ),
      ],
    );
  }
}

class _EmptyProducts extends StatelessWidget {
  const _EmptyProducts({required this.searchTerm});
  final String searchTerm;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.search_off,
            size: 64,
            color: AppTheme.border,
          ),
          const SizedBox(height: 16),
          Text(
            searchTerm.isNotEmpty
                ? 'Inga produkter matchar "$searchTerm"'
                : 'Inga produkter i denna kategori',
            style: const TextStyle(fontSize: 18, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}