import 'package:api_test/app_theme.dart';
import 'package:api_test/model/category_config.dart';
import 'package:api_test/model/imat/product.dart';
import 'package:api_test/model/imat_data_handler.dart';
import 'package:api_test/pages/account_view.dart';
import 'package:api_test/pages/checkout_view.dart';
import 'package:api_test/widgets/cart_preview_panel.dart';
import 'package:api_test/widgets/favorite_panel.dart';
import 'package:api_test/widgets/imat_hover.dart';
import 'package:api_test/widgets/help_view.dart';
import 'package:api_test/widgets/login_view.dart';
import 'package:api_test/widgets/product_card.dart';
import 'package:api_test/widgets/product_detail_modal.dart';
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
  bool _showLogin = false;
  bool _showCheckout = false;
  bool _showProfile = false;
  bool _showHelp = false;
  Product? _selectedProduct;
  bool _loginOpenForRegister = false;
  bool _openCheckoutAfterLogin = false;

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
    if (_selectedCategoryId == 'home') return 'Alla varor';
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
    final user = iMat.getUser();
    final isLoggedIn =
        customer.firstName.isNotEmpty || user.userName.isNotEmpty;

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
                totalCartItems: totalItems,
                favCount: favCount,
                isLoggedIn: isLoggedIn,
                customerFirstName: customer.firstName.isNotEmpty
                    ? customer.firstName
                    : user.userName,
                onLogoTap: () => _selectCategory('home'),
                onSearch: _handleSearch,
                onFavoritesTap: () => setState(() => _showFavorites = true),
                onHelpTap: () => setState(() => _showHelp = true),
                onCartTap: totalItems > 0
                    ? () => setState(() => _showCheckout = true)
                    : null,
                onLoginTap: () => setState(() => _showLogin = true),
                onProfileTap: isLoggedIn
                    ? () => setState(() => _showProfile = true)
                    : () => setState(() => _showLogin = true),
                onCartHoverEnter: () =>
                    setState(() => _showCartPreview = true),
                onCartHoverExit: () =>
                    setState(() => _showCartPreview = false),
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
                        onProductTap: (p) =>
                            setState(() => _selectedProduct = p),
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

          if (_showCartPreview && totalItems > 0)
            Positioned(
              top: 70,
              right: 20,
              child: CartPreviewPanel(
                cartItems: cartItems,
                iMat: iMat,
                onHoverEnter: () => setState(() => _showCartPreview = true),
                onHoverExit: () => setState(() => _showCartPreview = false),
              ),
            ),

          // ── Favorites overlay ────────────────────────────────────────────
          if (_showFavorites)
            Positioned.fill(
              child: FavoritesPanel(
                onClose: () => setState(() => _showFavorites = false),
              ),
            ),

          if (_showCheckout)
            Positioned.fill(
              child: CheckoutView(
                onClose: () => setState(() => _showCheckout = false),
                onRequireAuth: ({required bool register}) {
                  setState(() {
                    _loginOpenForRegister = register;
                    _openCheckoutAfterLogin = true;
                    _showLogin = true;
                  });
                },
              ),
            ),

          // Login above checkout so auth prompt can open login on top.
          if (_showLogin)
            Positioned.fill(
              child: LoginView(
                initialShowRegister: _loginOpenForRegister,
                onClose: () => setState(() {
                  _showLogin = false;
                  _loginOpenForRegister = false;
                  _openCheckoutAfterLogin = false;
                }),
                onLoggedIn: () => setState(() {
                  _showLogin = false;
                  _loginOpenForRegister = false;
                  if (_openCheckoutAfterLogin) {
                    _showCheckout = true;
                    _openCheckoutAfterLogin = false;
                  }
                }),
              ),
            ),

          if (_showProfile && isLoggedIn)
            Positioned.fill(
              child: AccountView(
                onClose: () => setState(() => _showProfile = false),
              ),
            ),

          if (_showHelp)
            Positioned.fill(
              child: HelpView(
                onClose: () => setState(() => _showHelp = false),
              ),
            ),

          if (_selectedProduct != null)
            Positioned.fill(
              child: ProductDetailModal(
                product: _selectedProduct!,
                onClose: () => setState(() => _selectedProduct = null),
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
    required this.totalCartItems,
    required this.favCount,
    required this.isLoggedIn,
    required this.customerFirstName,
    required this.onLogoTap,
    required this.onSearch,
    required this.onFavoritesTap,
    required this.onHelpTap,
    required this.onCartTap,
    required this.onLoginTap,
    required this.onProfileTap,
    required this.onCartHoverEnter,
    required this.onCartHoverExit,
  });

  final TextEditingController searchController;
  final int totalCartItems;
  final int favCount;
  final bool isLoggedIn;
  final String customerFirstName;
  final VoidCallback onLogoTap;
  final ValueChanged<String> onSearch;
  final VoidCallback onFavoritesTap;
  final VoidCallback onHelpTap;
  final VoidCallback? onCartTap;
  final VoidCallback onLoginTap;
  final VoidCallback onProfileTap;
  final VoidCallback onCartHoverEnter;
  final VoidCallback onCartHoverExit;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.header,
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(
          children: [
            _HeaderLogo(onTap: onLogoTap),
            const SizedBox(width: 16),
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 576),
                child: TextField(
                  controller: searchController,
                  onChanged: onSearch,
                  style: const TextStyle(
                    fontSize: 20,
                    color: AppTheme.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Sök efter produkter...',
                    hintStyle: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 20,
                    ),
                    filled: true,
                    fillColor: AppTheme.card,
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppTheme.textMuted,
                      size: 22,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppTheme.border,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppTheme.border,
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppTheme.header,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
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
            _HeaderBtn(
              onTap: onHelpTap,
              icon: Icons.help_outline,
              label: 'Hjälp',
              highlighted: false,
              hoverColor: const Color(0xFFEDE8DF),
            ),
            const SizedBox(width: 8),

          // Cart / Kassa button
          _CartButton(
            totalItems: totalCartItems,
            onTap: onCartTap,
            onHoverEnter: onCartHoverEnter,
            onHoverExit: onCartHoverExit,
          ),
          const SizedBox(width: 8),

          // Login / Profile button
          if (isLoggedIn)
            _HeaderBtn(
              onTap: onProfileTap,
              icon: Icons.person,
              label: customerFirstName.split(' ').first,
              highlighted: true,
              hoverColor: const Color(0xFFEDE8DF),
            )
          else
            _HeaderBtn(
              onTap: onLoginTap,
              icon: Icons.login,
              label: 'Logga in',
              highlighted: false,
              hoverColor: const Color(0xFFEDE8DF),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderLogo extends StatelessWidget {
  const _HeaderLogo({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ImatHoverSurface(
      onTap: onTap,
      color: Colors.transparent,
      hoverColor: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: const Text(
        'iMat',
        style: TextStyle(
          fontFamily: 'Georgia',
          fontSize: 30,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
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
    this.hoverColor,
  });

  final VoidCallback onTap;
  final IconData icon;
  final String label;
  final String? badge;
  final bool highlighted;
  final Color highlightColor;
  final Color highlightTextColor;
  final Color badgeColor;
  final Color? hoverColor;

  @override
  Widget build(BuildContext context) {
    final base = highlighted ? highlightColor : AppTheme.card;
    final hover =
        hoverColor ?? (highlighted ? darken(highlightColor, 0.08) : const Color(0xFFEDE8DF));

    return ImatHoverSurface(
      color: base,
      hoverColor: hover,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: highlighted ? highlightTextColor : AppTheme.border,
        width: 2,
      ),
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 22,
            color: highlighted ? highlightTextColor : AppTheme.textMuted,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 20,
              color: highlighted ? highlightTextColor : AppTheme.textMuted,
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
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton({
    required this.totalItems,
    required this.onTap,
    required this.onHoverEnter,
    required this.onHoverExit,
  });

  final int totalItems;
  final VoidCallback? onTap;
  final VoidCallback onHoverEnter;
  final VoidCallback onHoverExit;

  @override
  Widget build(BuildContext context) {
    final hasItems = totalItems > 0;

    return MouseRegion(
      onEnter: (_) {
        if (hasItems) onHoverEnter();
      },
      onExit: (_) => onHoverExit(),
      child: ImatHoverSurface(
        color: hasItems ? AppTheme.card : Colors.white.withValues(alpha: 0.3),
        hoverColor: hasItems
            ? const Color(0xFFEDE8DF)
            : Colors.white.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_cart,
              size: 26,
              color: hasItems
                  ? AppTheme.textPrimary
                  : Colors.white.withValues(alpha: 0.6),
            ),
            const SizedBox(width: 8),
            Text(
              'Kassa',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: hasItems
                    ? AppTheme.textPrimary
                    : Colors.white.withValues(alpha: 0.6),
              ),
            ),
            if (hasItems) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
    final controller = ScrollController();
    return Container(
      width: 256,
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
            child: Scrollbar(
              controller: controller,
              thumbVisibility: true,
              child: ListView(
                controller: controller,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                children: [
                  _SidebarItem(
                    name: 'Alla varor',
                    icon: '🏠',
                    selected: selectedId == 'home',
                    onTap: () => onSelect('home'),
                  ),
                  ...categoryGroups.map(
                    (g) => _SidebarItem(
                      name: g.name,
                      icon: g.icon,
                      selected: selectedId == g.id,
                      onTap: () => onSelect(g.id),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.name,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final base = selected ? AppTheme.sidebarAct : Colors.transparent;
    final hover = selected ? AppTheme.sidebarAct : Colors.white.withValues(alpha: 0.55);

    return ImatHoverSurface(
      onTap: onTap,
      color: base,
      hoverColor: hover,
      borderRadius: BorderRadius.circular(10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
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
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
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
class _MainContent extends StatefulWidget {
  const _MainContent({
    required this.headerTitle,
    required this.selectedCategoryId,
    required this.selectedSubcategoryId,
    required this.subcategories,
    required this.products,
    required this.searchTerm,
    required this.onProductTap,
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
  final ValueChanged<Product> onProductTap;
  final ValueChanged<String> onSubcategoryTap;
  final VoidCallback onClearSubcategory;
  final String headerGroupName;

  @override
  State<_MainContent> createState() => _MainContentState();
}

class _MainContentState extends State<_MainContent> {
  final ScrollController _productsController = ScrollController();

  @override
  void dispose() {
    _productsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Blue banner ────────────────────────────────────────────────────
        Container(
          width: double.infinity,
          color: AppTheme.header,
          padding: const EdgeInsets.fromLTRB(32, 16, 32, 16),
          child: Text(
            widget.headerTitle,
            style: const TextStyle(
              fontSize: 30,
              color: Colors.white,
              fontFamily: 'Georgia',
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (widget.selectedCategoryId != 'home' &&
            widget.searchTerm.isEmpty &&
            widget.subcategories.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 16, 32, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SubcategoryCompactRow(
                  subcategories: widget.subcategories,
                  selectedId: widget.selectedSubcategoryId,
                  onTap: widget.onSubcategoryTap,
                ),
                if (widget.selectedSubcategoryId != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _ClickableTextLink(
                      label: '← Visa alla i ${widget.headerGroupName}',
                      onTap: widget.onClearSubcategory,
                    ),
                  ),
              ],
            ),
          ),

        Expanded(
          child: widget.products.isEmpty
              ? _EmptyProducts(searchTerm: widget.searchTerm)
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth > 1200
                        ? 4
                        : constraints.maxWidth > 900
                            ? 3
                            : constraints.maxWidth > 600
                                ? 2
                                : 1;
                    return Scrollbar(
                      controller: _productsController,
                      thumbVisibility: true,
                      child: GridView.builder(
                        controller: _productsController,
                        padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisExtent: 352,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                        ),
                        itemCount: widget.products.length,
                        itemBuilder: (_, i) => ProductCard(
                          product: widget.products[i],
                          onImageTap: () =>
                              widget.onProductTap(widget.products[i]),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ClickableTextLink extends StatefulWidget {
  const _ClickableTextLink({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  State<_ClickableTextLink> createState() => _ClickableTextLinkState();
}

class _ClickableTextLinkState extends State<_ClickableTextLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Text(
          widget.label,
          style: TextStyle(
            color: _hovered ? const Color(0xFF16406A) : AppTheme.header,
            fontSize: 20,
            fontWeight: _hovered ? FontWeight.w600 : FontWeight.normal,
            decoration: TextDecoration.underline,
            decorationColor: AppTheme.header,
          ),
        ),
      ),
    );
  }
}

class _SubcategoryCompactRow extends StatelessWidget {
  const _SubcategoryCompactRow({
    super.key,
    required this.subcategories,
    required this.selectedId,
    required this.onTap,
  });

  final List<SubCategoryConfig> subcategories;
  final String? selectedId;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final controller = ScrollController();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 52,
        child: Scrollbar(
          controller: controller,
          thumbVisibility: true,
          child: ListView.separated(
            controller: controller,
            scrollDirection: Axis.horizontal,
            itemCount: subcategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final sub = subcategories[i];
              return _SubcategoryChip(
                sub: sub,
                isSelected: selectedId == sub.id,
                dimmed: selectedId != null && selectedId != sub.id,
                onTap: () => onTap(sub.id),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SubcategoryChip extends StatefulWidget {
  const _SubcategoryChip({
    required this.sub,
    required this.isSelected,
    required this.dimmed,
    required this.onTap,
  });

  final SubCategoryConfig sub;
  final bool isSelected;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  State<_SubcategoryChip> createState() => _SubcategoryChipState();
}

class _SubcategoryChipState extends State<_SubcategoryChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          transform: Matrix4.identity()..scale(_hovered ? 1.04 : 1.0),
          transformAlignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [widget.sub.gradientStart, widget.sub.gradientEnd],
            ),
            borderRadius: BorderRadius.circular(999),
            border: widget.isSelected
                ? Border.all(color: AppTheme.header, width: 3)
                : Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
            boxShadow: [
              BoxShadow(
                color: widget.sub.gradientEnd.withValues(
                  alpha: _hovered ? 0.35 : 0.22,
                ),
                blurRadius: _hovered ? 10 : 6,
                offset: Offset(0, _hovered ? 5 : 3),
              ),
            ],
          ),
          child: Opacity(
            opacity: widget.dimmed ? 0.75 : 1.0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.sub.icon, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text(
                  widget.sub.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    shadows: [
                      Shadow(blurRadius: 3, color: Colors.black38),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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