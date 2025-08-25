import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:dine_dash/global/session_manager.dart';
import 'package:dine_dash/global/cart_manager.dart'; // <-- Import the global cart manager

const Color kPrimaryColor = Color(0xFF84B750);

// Home Page
class HomePage extends StatelessWidget {
  HomePage({super.key});

  final GlobalKey mealsKey = GlobalKey();

  final List<Map<String, dynamic>> meals = const [
    {
      'name': 'Jollof Rice',
      'image': 'assets/images/fried_rice.jpg',
      'price': 2500,
      'desc':
          'Classic rice dish. Served with veggies and protein of your choice.',
      'rating': 4.5,
    },
    {
      'name': 'Grilled Chicken',
      'image': 'assets/images/grilled_chicken.jpg',
      'price': 6000,
      'desc':
          'Juicy chicken grilled to perfection, seasoned with our special house spices.',
      'rating': 4.8,
    },
    {
      'name': 'Eru & Water Fufu',
      'image': 'assets/images/eru_water_fufu.jpg',
      'price': 3500,
      'desc':
          'Traditional Cameroonian delicacy made with eru leaves and soft water fufu.',
      'rating': 4.2,
    },
    {
      'name': 'Ndole',
      'image': 'assets/images/ndole.jpg',
      'price': 2000,
      'desc':
          'A savory stew of bitter leaves, peanuts, and assorted meats. A true taste of Cameroon.',
      'rating': 4.7,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: _ResponsiveDrawer(),
      body: Stack(
        children: [
          // --- Main scrollable content ---
          Positioned.fill(
            top: 100,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // --- Hero section with call to action ---
                  _HeroSection(
                    onOrderNow: () {
                      final ctx = mealsKey.currentContext;
                      if (ctx != null) {
                        Scrollable.ensureVisible(
                          ctx,
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 32),
                  // --- Meals grid section ---
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 16.0,
                    ),
                    child: _MealsSection(meals: meals, key: mealsKey),
                  ),
                  // --- Fast delivery info section ---
                  const _FastDeliverySection(),
                  // --- Customer reviews section ---
                  const _ReviewsSection(),
                  // --- Footer section ---
                  const FooterSection(),
                ],
              ),
            ),
          ),
          // --- Fixed header (top bar) ---
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 70,
              width: double.infinity,
              color: kPrimaryColor,
            ),
          ),
          // --- Fixed floating navigation bar ---
          Positioned(
            top: 70,
            left: 0,
            right: 0,
            child: const _FloatingNavBar(),
          ),
        ],
      ),
    );
  }
}

// Floating Navigation Bar
class _FloatingNavBar extends StatefulWidget {
  const _FloatingNavBar();

  @override
  State<_FloatingNavBar> createState() => _FloatingNavBarState();
}

class _FloatingNavBarState extends State<_FloatingNavBar> {
  @override
  void initState() {
    super.initState();
    // Listen for changes in the cart so the UI updates when items are added/removed
    cartManager.addListener(_cartListener);
  }

  @override
  void dispose() {
    cartManager.removeListener(_cartListener);
    super.dispose();
  }

  // Called whenever the cart changes to trigger a rebuild
  void _cartListener() {
    setState(() {});
  }

  // Open cart as a bottom sheet
  void _openCartDrawer({List<Map<String, dynamic>>? mealsToShow}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _CartDrawer(
          meals: mealsToShow ?? cartManager.items,
          showSelection: mealsToShow == null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;
    final String currentRoute = ModalRoute.of(context)?.settings.name ?? '/';
    final int cartCount = cartManager.count;

    // Cart icon button with dynamic badge
    Widget cartIconButton = Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: Image.asset(
            'assets/icons/cart.png',
            width: 26,
            height: 26,
            color: kPrimaryColor,
          ),
          onPressed: () => _openCartDrawer(),
        ),
        // Red badge with cart count
        Positioned(
          right: 2,
          top: 2,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
            child: Center(
              child: Text(
                '$cartCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );

    return Stack(
      children: [
        // Main navigation bar
        Transform.translate(
          offset: const Offset(0, -30),
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: isWide ? 40 : 10),
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.10),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Logo
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 40,
                    height: 40,
                  ),
                ),
                const Text(
                  'DineDash',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    color: kPrimaryColor,
                  ),
                ),
                const Spacer(),
                if (isWide) ...[
                  // Navigation buttons with icons and active state
                  _NavBarButton(
                    label: 'Home',
                    route: '/',
                    icon: Icons.home,
                    active: currentRoute == '/',
                    color: kPrimaryColor,
                  ),
                  _NavBarButton(
                    label: 'Dishes',
                    route: '/dishes',
                    icon: Icons.restaurant_menu,
                    active: currentRoute == '/dishes',
                    color: kPrimaryColor,
                  ),
                  _NavBarButton(
                    label: 'Info',
                    route: '/info',
                    icon: Icons.info,
                    active: currentRoute == '/info',
                    color: kPrimaryColor,
                  ),
                  // Profile button with icon and session logic
                  TextButton.icon(
                    onPressed: () {
                      if (SessionManager.isLoggedIn) {
                        Navigator.pushNamed(context, '/profile');
                      } else {
                        Navigator.pushNamed(context, '/signup');
                      }
                    },
                    icon: Padding(
                      padding: const EdgeInsets.only(right: 4.0),
                      child: Image.asset(
                        'assets/icons/user-nav.png',
                        width: 22,
                        height: 22,
                      ),
                    ),
                    label: Text(
                      SessionManager.isLoggedIn
                          ? SessionManager.firstName
                          : 'Profile',
                      style: const TextStyle(
                        color: kPrimaryColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  // Cart button with badge
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0, right: 16.0),
                    child: cartIconButton,
                  ),
                ] else
                  // Mobile: cart icon left of menu
                  Row(
                    children: [
                      cartIconButton,
                      Builder(
                        builder:
                            (context) => IconButton(
                              icon: const Icon(
                                Icons.menu,
                                color: kPrimaryColor,
                              ),
                              onPressed:
                                  () => Scaffold.of(context).openDrawer(),
                            ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        
      ],
    );
  }
}

// Navigation Bar Button
class _NavBarButton extends StatelessWidget {
  final String label;
  final String route;
  final IconData? icon;
  final bool active;
  final Color color;

  const _NavBarButton({
    required this.label,
    required this.route,
    this.icon,
    this.active = false,
    this.color = kPrimaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration:
          active
              ? const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: kPrimaryColor, width: 3),
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              )
              : null,
      child: TextButton.icon(
        onPressed: () {
          if (ModalRoute.of(context)?.settings.name != route) {
            Navigator.pushReplacementNamed(context, route);
          }
        },
        icon:
            icon != null
                ? Icon(icon, color: color, size: 20)
                : const SizedBox.shrink(),
        label: Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: 16,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }
}

// Hero Section
class _HeroSection extends StatelessWidget {
  final VoidCallback? onOrderNow;
  const _HeroSection({this.onOrderNow});

  @override
  Widget build(BuildContext context) {
    final double horizontalPadding =
        MediaQuery.of(context).size.width < 600 ? 12 : 32;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 16,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            children: [
              SizedBox(
                width: double.infinity,
                height: 410,
                child: Image.asset(
                  'assets/images/hero_background.jpg',
                  fit: BoxFit.cover,
                ),
              ),
              Container(
                width: double.infinity,
                height: 410,
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.5)),
              ),
              Positioned.fill(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  blurRadius: 8,
                                  color: Colors.black54,
                                  offset: Offset(2, 2),
                                ),
                              ],
                            ),
                            children: [
                              const TextSpan(text: 'Welcome to '),
                              TextSpan(
                                text: 'Dine Dash',
                                style: TextStyle(
                                  color: kPrimaryColor,
                                  fontSize: 38,
                                  shadows: const [
                                    Shadow(
                                      blurRadius: 8,
                                      color: Colors.black54,
                                      offset: Offset(2, 2),
                                    ),
                                  ],
                                ),
                              ),
                              const TextSpan(text: ' Restaurant!'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Delicious meals, delivered fresh.',
                          style: TextStyle(color: Colors.white70, fontSize: 20),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 28),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: kPrimaryColor,
                                  width: 1,
                                ),
                                foregroundColor: kPrimaryColor,
                                backgroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              onPressed: () {
                                Navigator.pushNamed(context, '/dishes');
                              },
                              child: const Text('View Menu'),
                            ),
                            const SizedBox(width: 16),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              onPressed: onOrderNow,
                              child: const Text('Order Now'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Meals Section
class _MealsSection extends StatelessWidget {
  final List<Map<String, dynamic>> meals;
  const _MealsSection({required this.meals, super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount =
        width > 1100
            ? 4
            : width > 800
            ? 3
            : width > 600
            ? 2
            : 1;

    double titleFontSize;
    if (width > 1100) {
      titleFontSize = 28;
    } else if (width > 800) {
      titleFontSize = 24;
    } else if (width > 600) {
      titleFontSize = 20;
    } else {
      titleFontSize = 18;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Meals section header and "View All" button
        Row(
          children: [
            Text(
              'Most Ordered Meals',
              style: TextStyle(
                fontSize: titleFontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => Navigator.pushNamed(context, '/dishes'),
              icon: Image.asset(
                'assets/icons/next.png',
                width: 20,
                height: 20,
                color: Colors.white,
              ),
              label: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Meals grid
        LayoutBuilder(
          builder: (context, constraints) {
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: meals.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 3 / 3.8,
              ),
              itemBuilder: (context, index) {
                final meal = meals[index];
                return _MealCard(
                  name: meal['name'],
                  image: meal['image'],
                  price: meal['price'],
                  desc: meal['desc'],
                  rating: meal['rating'],
                );
              },
            );
          },
        ),
      ],
    );
  }
}

// Meal Card
class _MealCard extends StatefulWidget {
  final String name;
  final String image;
  final int price;
  final String desc;
  final double rating;

  const _MealCard({
    required this.name,
    required this.image,
    required this.price,
    required this.desc,
    required this.rating,
  });

  @override
  State<_MealCard> createState() => _MealCardState();
}

class _MealCardState extends State<_MealCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    // final bool isLoggedIn = false; 

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color:
                  _hovering ? kPrimaryColor.withOpacity(0.3) : Colors.black12,
              blurRadius: _hovering ? 16 : 8,
              offset: const Offset(0, 4),
            ),
          ],
          border:
              _hovering
                  ? const Border(
                    bottom: BorderSide(color: kPrimaryColor, width: 2),
                  )
                  : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Dish image
            Expanded(
              flex: 5,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Image.asset(
                  widget.image,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            // Dish details and actions
            Expanded(
              flex: 5,
              child: Padding(
                padding: EdgeInsets.fromLTRB(12, 12, 12, isMobile ? 32 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Dish name
                    Text(
                      widget.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Dish description
                    Text(
                      widget.desc,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Rating stars
                    _RatingStars(rating: widget.rating),
                    const Spacer(),
                    // Price, Order Now, and Add to Cart buttons
                    Row(
                      children: [
                        Text(
                          '${widget.price} XAF',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: kPrimaryColor,
                          ),
                        ),
                        const Spacer(),
                        // Order Now button
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                          ),
                          onPressed: () {
                            if (!SessionManager.isLoggedIn) {
                              Navigator.pushNamed(context, '/signup');
                            } else {
                              // Show only this meal in the cart drawer
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder:
                                    (context) => _CartDrawer(
                                      meals: [
                                        {
                                          'name': widget.name,
                                          'image': widget.image,
                                          'price': widget.price,
                                        },
                                      ],
                                      showSelection: false,
                                    ),
                              );
                            }
                          },
                          icon: Image.asset(
                            'assets/icons/buy.png',
                            width: 16,
                            height: 16,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Order Now',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Add to Cart Button 
                        IconButton(
                          icon: Image.asset(
                            'assets/icons/add-to-cart.png',
                            width: 22,
                            height: 22,
                            color: kPrimaryColor,
                          ),
                          tooltip: 'Add to Cart',
                          onPressed: () {
                            if (!SessionManager.isLoggedIn) {
                              Navigator.pushNamed(context, '/signup');
                            } else {
                              cartManager.add({
                                'name': widget.name,
                                'image': widget.image,
                                'price': widget.price,
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${widget.name} added to cart!',
                                  ),
                                  duration: const Duration(milliseconds: 900),
                                  backgroundColor: kPrimaryColor,
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Rating Stars Widget
class _RatingStars extends StatelessWidget {
  final double rating;
  const _RatingStars({required this.rating});

  @override
  Widget build(BuildContext context) {
    int fullStars = rating.floor();
    bool halfStar = (rating - fullStars) >= 0.5;
    return Row(
      children: [
        ...List.generate(
          fullStars,
          (index) => const Icon(Icons.star, color: Colors.amber, size: 16),
        ),
        if (halfStar)
          const Icon(Icons.star_half, color: Colors.amber, size: 16),
        ...List.generate(
          5 - fullStars - (halfStar ? 1 : 0),
          (index) =>
              const Icon(Icons.star_border, color: Colors.amber, size: 16),
        ),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }
}

// Responsive Drawer for mobile navigation
class _ResponsiveDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final String currentRoute = ModalRoute.of(context)?.settings.name ?? '/';

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: kPrimaryColor),
            child: Row(
              children: [
                Image.asset('assets/images/logo.png', width: 40, height: 40),
                const SizedBox(width: 10),
                const Text(
                  'DineDash',
                  style: TextStyle(color: Colors.white, fontSize: 22),
                ),
              ],
            ),
          ),
          _DrawerNavItem(
            label: 'Home',
            route: '/',
            active: currentRoute == '/',
          ),
          _DrawerNavItem(
            label: 'Dishes',
            route: '/dishes',
            active: currentRoute == '/dishes',
          ),
          _DrawerNavItem(
            label: 'Info',
            route: '/info',
            active: currentRoute == '/info',
          ),
          // Profile ListTile with session logic
          ListTile(
            leading: Image.asset(
              'assets/icons/user-nav.png',
              width: 22,
              height: 22,
            ),
            title: Text(
              SessionManager.isLoggedIn ? SessionManager.firstName : 'Profile',
              style: const TextStyle(
                color: kPrimaryColor,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              if (SessionManager.isLoggedIn) {
                Navigator.pushNamed(context, '/profile');
              } else {
                Navigator.pushNamed(context, '/signup');
              }
            },
          ),
        ],
      ),
    );
  }
}

// Drawer Navigation Item
class _DrawerNavItem extends StatelessWidget {
  final String label;
  final String route;
  final bool active;

  const _DrawerNavItem({
    required this.label,
    required this.route,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          color: active ? kPrimaryColor : Colors.black87,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      selected: active,
      selectedTileColor: kPrimaryColor.withOpacity(0.08),
      onTap: () {
        Navigator.pop(context);
        if (ModalRoute.of(context)?.settings.name != route) {
          Navigator.pushNamed(context, route);
        }
      },
    );
  }
}

// Fast Delivery Section
class _FastDeliverySection extends StatelessWidget {
  const _FastDeliverySection();

  @override
  Widget build(BuildContext context) {
    final double heroHeight = 450;
    final isWide = MediaQuery.of(context).size.width > 900;
    final double sectionMaxWidth =
        MediaQuery.of(context).size.width > 1200
            ? 1100
            : MediaQuery.of(context).size.width * 0.92;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32.0),
      child: Center(
        child: SizedBox(
          width: sectionMaxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Section title
              Text(
                'Why Choose Us For Delivery?',
                style: TextStyle(
                  fontSize: isWide ? 28 : 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 44),
              // Responsive layout for delivery info
              SizedBox(
                height: heroHeight,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final double sectionWidth = constraints.maxWidth / 2;
                    final double imageHeight = heroHeight * 0.92;
                    final bool isMobile = constraints.maxWidth < 700;

                    if (isMobile) {
                      // Mobile layout for delivery section
                      const double greenHeight = 149;
                      const double imageHeight = 195;
                      const double imageProtrude = 10;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Green section with bike image
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  height: greenHeight,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: kPrimaryColor,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(24),
                                      topRight: Radius.circular(24),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.13),
                                        blurRadius: 18,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                ),
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: -imageProtrude,
                                  child: Center(
                                    child: Image.asset(
                                      'assets/images/delivery_bike.png',
                                      height: imageHeight,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            // White section for delivery text and keypoints
                            Container(
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(24),
                                  bottomRight: Radius.circular(24),
                                ),
                              ),
                              padding: const EdgeInsets.fromLTRB(10, 15, 16, 4),
                              margin: const EdgeInsets.only(top: 9),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Fast Delivery label
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: kPrimaryColor,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Image.asset(
                                          'assets/icons/fast-delivery.png',
                                          width: 28,
                                          height: 28,
                                        ),
                                        const SizedBox(width: 10),
                                        const Text(
                                          'Fast Delivery',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  // Delivery description text
                                  Flexible(
                                    fit: FlexFit.loose,
                                    child: const Text(
                                      'Get your food delivered hot and fresh in record time! Our delivery service is designed for speed, safety, and satisfaction.',
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  // Delivery key points
                                  const _DeliveryKeyPoints(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // Desktop/tablet layout for delivery section
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Green background section
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: kPrimaryColor,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(24),
                                    bottomLeft: Radius.circular(24),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.13),
                                      blurRadius: 18,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                height: heroHeight,
                              ),
                            ),
                            // White background section with text and keypoints
                            Expanded(
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.only(
                                    topRight: Radius.circular(24),
                                    bottomRight: Radius.circular(24),
                                  ),
                                ),
                                padding: EdgeInsets.only(
                                  left: isWide ? 56 : 36,
                                  right: isWide ? 32 : 16,
                                  top: isWide ? 32 : 25,
                                  bottom: isWide ? 32 : 20,
                                ),
                                height: heroHeight,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: kPrimaryColor,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Image.asset(
                                            'assets/icons/fast-delivery.png',
                                            width: 28,
                                            height: 28,
                                          ),
                                          const SizedBox(width: 10),
                                          const Text(
                                            'Fast Delivery',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    const Text(
                                      'Get your food delivered hot and fresh in record time! Our delivery service is designed for speed, safety, and satisfaction.',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    const _DeliveryKeyPoints(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        // Delivery bike image
                        Positioned(
                          left: sectionWidth - (imageHeight * 0.9),
                          top: heroHeight * 0.05,
                          child: IgnorePointer(
                            child: Image.asset(
                              'assets/images/delivery_bike.png',
                              height: imageHeight,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Delivery Key Points
class _DeliveryKeyPoints extends StatelessWidget {
  const _DeliveryKeyPoints();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        _DeliveryPoint(text: 'Lightning-fast delivery times'),
        _DeliveryPoint(text: 'Real-time order tracking'),
        _DeliveryPoint(text: 'Friendly and professional riders'),
        _DeliveryPoint(text: 'Food arrives hot and fresh'),
      ],
    );
  }
}

// Delivery Point Row
class _DeliveryPoint extends StatelessWidget {
  final String text;
  const _DeliveryPoint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Image.asset(
            'assets/icons/check.png',
            width: 18,
            height: 18,
            color: kPrimaryColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

// Customer Reviews Section
class _ReviewsSection extends StatelessWidget {
  final List<Map<String, dynamic>> reviews = const [
    {
      'name': 'Mr Nguchi',
      'image': 'assets/images/customer1.jpg',
      'rating': 5,
      'review': 'Amazing food and super fast delivery! Highly recommended.',
    },
    {
      'name': 'Munoh Pius',
      'image': 'assets/images/customer2.JPEG',
      'rating': 4,
      'review': 'Great taste and friendly riders. Will order again.',
    },
    {
      'name': 'Fonyuy Elvis',
      'image': 'assets/images/customer3.jpeg',
      'rating': 5,
      'review': 'Best restaurant in town! The meals are always fresh.',
    },
    {
      'name': 'Neba Romeo',
      'image': 'assets/images/customer4.jpeg',
      'rating': 4,
      'review': 'Loved the jollof rice. Delivery was quick and smooth.',
    },
    {
      'name': 'Tanyi Collins',
      'image': 'assets/images/customer5.jpeg',
      'rating': 5,
      'review': 'Excellent service and delicious meals every time.',
    },
    {
      'name': 'Achu Mercy',
      'image': 'assets/images/customer6.jpeg',
      'rating': 5,
      'review': 'The delivery was fast and the food was still hot!',
    },
    {
      'name': 'Njie Favour',
      'image': 'assets/images/customer7.jpeg',
      'rating': 4,
      'review': 'Very professional staff and tasty food.',
    },
    {
      'name': 'Manka Judith',
      'image': 'assets/images/customer8.jpeg',
      'rating': 5,
      'review': 'I love the variety on the menu. Always satisfied!',
    },
  ];

  const _ReviewsSection();

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isWide = width > 900;
    final bool isMobile = width < 700;

    return Padding(
      padding: EdgeInsets.only(
        top: isMobile ? 30 : 40,
        bottom: isMobile ? 56 : 32,
        left: 0,
        right: 0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'What Our Customers Say',
            style: TextStyle(
              fontSize: isWide ? 26 : 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: isWide ? 340 : 320,
            child: PageView.builder(
              controller: PageController(viewportFraction: isWide ? 0.22 : 0.8),
              itemCount: reviews.length,
              itemBuilder: (context, index) {
                final review = reviews[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: _ReviewCard(
                    name: review['name'],
                    image: review['image'],
                    rating: review['rating'],
                    review: review['review'],
                    isWide: isWide,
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

// Review Card
class _ReviewCard extends StatelessWidget {
  final String name;
  final String image;
  final int rating;
  final String review;
  final bool isWide;

  const _ReviewCard({
    required this.name,
    required this.image,
    required this.rating,
    required this.review,
    this.isWide = false,
  });

  @override
  Widget build(BuildContext context) {
    final double cardWidth = isWide ? 210 : double.infinity;
    final double cardHeight = isWide ? 300 : 270;

    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: cardWidth,
        height: cardHeight,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Customer image with green circular border
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: kPrimaryColor, width: 3),
              ),
              child: CircleAvatar(
                backgroundImage: AssetImage(image),
                radius: 54,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: kPrimaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => Icon(
                  i < rating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Text(
                review,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Footer Section
class FooterSection extends StatelessWidget {
  const FooterSection();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isWide = width > 700;
    return Container(
      width: double.infinity,
      color: const Color(0xFF232323),
      padding: EdgeInsets.symmetric(
        vertical: isWide ? 40 : 32,
        horizontal: isWide ? 64 : 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'DineDash Restaurant',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 22,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Delicious meals, delivered fresh. Cameroon\'s best food delivery experience.',
            style: TextStyle(color: Colors.white70, fontSize: 15),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          // Newsletter subscription
          SizedBox(
            width: isWide ? 400 : double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                    style: const TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Enter your email',
                      hintStyle: const TextStyle(color: Colors.black54),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {},
                  child: const Text('Subscribe'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            '© 2025 DineDash. All rights reserved.',
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// --- Cart Drawer Widget with Multi-Page Flow ---
class _CartDrawer extends StatefulWidget {
  final List<Map<String, dynamic>> meals;
  final bool
  showSelection; 

  const _CartDrawer({required this.meals, this.showSelection = true});

  @override
  State<_CartDrawer> createState() => _CartDrawerState();
}

class _CartDrawerState extends State<_CartDrawer> {
  late Set<int> selectedIndexes;
  int currentPage = 0; // 0 = cart, 1 = delivery/pickup selection

  // Delivery/Pickup selection state
  String deliveryType = 'delivery'; // 'delivery' or 'pickup'
  String deliveryLocation = '';

  @override
  void initState() {
    super.initState();
    // By default, all meals are selected if showSelection is true
    selectedIndexes =
        widget.showSelection
            ? Set<int>.from(List.generate(widget.meals.length, (i) => i))
            : {0}; // Only one meal for order now
  }

  // Calculate the total price of all selected meals
  int get totalSelectedPrice {
    int total = 0;
    for (var idx in selectedIndexes) {
      if (idx < widget.meals.length) {
        total += widget.meals[idx]['price'] as int;
      }
    }
    // Add delivery fee if delivery is selected and on page 1
    if (currentPage == 1 && deliveryType == 'delivery') {
      total += 500;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    // Use DraggableScrollableSheet for bottom sheet behavior
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.3,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 18,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child:
              currentPage == 0
                  // --- PAGE 1: Cart Selection ---
                  ? Column(
                    children: [
                      // --- Drag handle for the drawer ---
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Container(
                          width: 40,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      // --- Header row with title and close button ---
                      Row(
                        children: [
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text(
                              'Your Cart',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                color: kPrimaryColor,
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: Colors.black54,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const Divider(),
                      // --- Cart items section ---
                      if (widget.meals.isEmpty)
                        // --- If cart is empty, show message ---
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Text(
                            'No items in cart.',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 16,
                            ),
                          ),
                        )
                      else
                        // --- List of cart items, scrollable if too many ---
                        Expanded(
                          child: ListView.builder(
                            controller: scrollController,
                            itemCount: widget.meals.length,
                            itemBuilder: (context, index) {
                              final item = widget.meals[index];
                              final isSelected = selectedIndexes.contains(
                                index,
                              );
                              return Card(
                                margin: const EdgeInsets.symmetric(
                                  vertical: 6,
                                  horizontal: 12,
                                ),
                                child: ListTile(
                                  leading: Image.asset(
                                    item['image'],
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                  ),
                                  title: Text(item['name']),
                                  subtitle: Text('${item['price']} XAF'),
                                  trailing:
                                      widget.showSelection
                                          ? Checkbox(
                                            value: isSelected,
                                            onChanged: (val) {
                                              setState(() {
                                                if (isSelected) {
                                                  selectedIndexes.remove(index);
                                                } else {
                                                  selectedIndexes.add(index);
                                                }
                                              });
                                            },
                                            activeColor: kPrimaryColor,
                                          )
                                          : null,
                                ),
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 16),
                      // --- Bottom row: Clear Cart, Total Price, and Next Button (horizontally scrollable) ---
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18.0,
                          vertical: 8,
                        ),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // --- Clear Cart Button (first position) ---
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red[400],
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                ),
                                onPressed: () {
                                  // Clear the cart and close the drawer
                                  cartManager.clear();
                                  Navigator.pop(context);
                                },
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                label: const Text('Clear Cart'),
                              ),
                              const SizedBox(width: 12),
                              // --- Total price box ---
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  'Total: $totalSelectedPrice XAF',
                                  style: const TextStyle(
                                    color: kPrimaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // --- Next button (was Pay) ---
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kPrimaryColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                ),
                                onPressed:
                                    selectedIndexes.isEmpty
                                        ? null
                                        : () {
                                          // Go to next page (delivery/pickup selection)
                                          setState(() {
                                            currentPage = 1;
                                          });
                                        },
                                icon: const Icon(
                                  Icons.arrow_forward,
                                  color: Colors.white,
                                ),
                                label: const Text('Next'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                  // --- PAGE 2: Delivery/Pickup Selection ---
                  : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Drag handle for the drawer ---
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Container(
                          width: 40,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      // --- Header row with back and close button ---
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: kPrimaryColor,
                            ),
                            onPressed: () => setState(() => currentPage = 0),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.0),
                            child: Text(
                              'Checkout',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                color: kPrimaryColor,
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: Colors.black54,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const Divider(),
                      // --- Delivery/Pickup Toggle Buttons ---
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18.0,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            // --- Pickup Button ---
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      deliveryType == 'pickup'
                                          ? kPrimaryColor
                                          : Colors.grey[400],
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 0,
                                    vertical: 14,
                                  ),
                                ),
                                onPressed: () {
                                  setState(() {
                                    deliveryType = 'pickup';
                                  });
                                },
                                icon: Image.asset(
                                  'assets/icons/pin-map.png', // Provide this icon
                                  width: 22,
                                  height: 22,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'Pickup',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // --- Delivery Button ---
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      deliveryType == 'delivery'
                                          ? kPrimaryColor
                                          : Colors.grey[400],
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 0,
                                    vertical: 14,
                                  ),
                                ),
                                onPressed: () {
                                  setState(() {
                                    deliveryType = 'delivery';
                                  });
                                },
                                icon: Image.asset(
                                  'assets/icons/fast-delivery.png', // Provide this icon
                                  width: 22,
                                  height: 22,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'Delivery',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      // --- Delivery Section ---
                      if (deliveryType == 'delivery') ...[
                        // --- Location Input Field ---
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: TextField(
                            decoration: InputDecoration(
                              labelText: 'Enter your location',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  16,
                                ), // Rounded borders
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color:
                                      kPrimaryColor, // Green border when active
                                  width: 2,
                                ),
                              ),
                            ),
                            onChanged: (val) {
                              setState(() {
                                deliveryLocation = val;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 18),
                        // --- Delivery Info Card ---
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18.0),
                          child: Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            elevation: 6,
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Location entered by user
                                  Text(
                                    deliveryLocation.isEmpty
                                        ? 'Your Location'
                                        : deliveryLocation,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Delivery fee info
                                  const Text(
                                    'Delivery Fee: 500 XAF',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black54,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  // Bottom row: delivery time and icon
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      // Delivery time
                                      const Text(
                                        '15 mins',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: kPrimaryColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      // Delivery time icon (significantly larger)
                                      Image.asset(
                                        'assets/icons/bike-3d.png', // Provide this icon
                                        width: 64, // Increased size
                                        height: 64,
                                        // color: kPrimaryColor,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                      // --- Pickup Section ---
                      if (deliveryType == 'pickup') ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18.0),
                          child: Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            elevation: 6,
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Restaurant name
                                  const Text(
                                    'DineDash Restaurant',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Restaurant location
                                  const Text(
                                    'Campaign Street - St 2',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black54,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  // Bottom row: 2 icons at both ends (significantly larger)
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Image.asset(
                                        'assets/icons/shadow-gps.png', // Provide this icon
                                        width: 64, // Increased size
                                        height: 64,
                                        // color: kPrimaryColor,
                                      ),
                                      Image.asset(
                                        'assets/icons/restau-location.png', // Provide this icon
                                        width: 64, // Increased size
                                        height: 64,
                                        color: kPrimaryColor,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      // --- Total Price and Pay Button Section ---
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18.0,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Total price
                            Text(
                              'Total: $totalSelectedPrice XAF',
                              style: const TextStyle(
                                color: kPrimaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            // Pay button
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimaryColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 14,
                                ),
                              ),
                              onPressed: () {
                                // Implement payment logic here
                                Navigator.pop(context);
                              },
                              icon: Image.asset(
                                'assets/icons/buy.png',
                                width: 20,
                                height: 20,
                                color: Colors.white,
                              ),
                              label: const Text('Pay'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
        );
      },
    );
  }
}
