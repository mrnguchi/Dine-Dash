import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:dine_dash/global/session_manager.dart';
import 'package:dine_dash/global/cart_manager.dart';

const Color kPrimaryColor = Color(0xFF84B750);

// --- Navigation Bar Button (with icon and active state) ---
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

// --- Floating Navigation Bar (fixed at top, with icons and active state) ---
class _FloatingNavBar extends StatefulWidget {
  const _FloatingNavBar();

  @override
  State<_FloatingNavBar> createState() => _FloatingNavBarState();
}

class _FloatingNavBarState extends State<_FloatingNavBar> {
  @override
  void initState() {
    super.initState();
    cartManager.addListener(_cartListener);
  }

  @override
  void dispose() {
    cartManager.removeListener(_cartListener);
    super.dispose();
  }

  void _cartListener() {
    setState(() {});
  }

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
    final String currentRoute =
        ModalRoute.of(context)?.settings.name ?? '/info';
    final int cartCount = cartManager.count;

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
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0, right: 16.0),
                    child: cartIconButton,
                  ),
                ] else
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

// --- Cart Drawer Widget with Multi-Page Flow (same as home/dishes page) ---
class _CartDrawer extends StatefulWidget {
  final List<Map<String, dynamic>> meals;
  final bool showSelection;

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
    selectedIndexes =
        widget.showSelection
            ? Set<int>.from(List.generate(widget.meals.length, (i) => i))
            : {0};
  }

  int get totalSelectedPrice {
    int total = 0;
    for (var idx in selectedIndexes) {
      if (idx < widget.meals.length) {
        total += widget.meals[idx]['price'] as int;
      }
    }
    if (currentPage == 1 && deliveryType == 'delivery') {
      total += 500;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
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
                      if (widget.meals.isEmpty)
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
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18.0,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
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
                                  'assets/icons/pin-map.png',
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
                                  'assets/icons/fast-delivery.png',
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
                      if (deliveryType == 'delivery') ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: TextField(
                            decoration: InputDecoration(
                              labelText: 'Enter your location',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: kPrimaryColor,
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
                                  const Text(
                                    'Delivery Fee: 500 XAF',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black54,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        '15 mins',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: kPrimaryColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Image.asset(
                                        'assets/icons/bike-3d.png',
                                        width: 64,
                                        height: 64,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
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
                                  const Text(
                                    'DineDash Restaurant',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Campaign Street - St 2',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black54,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Image.asset(
                                        'assets/icons/shadow-gps.png',
                                        width: 64,
                                        height: 64,
                                      ),
                                      Image.asset(
                                        'assets/icons/restau-location.png',
                                        width: 64,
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
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18.0,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total: $totalSelectedPrice XAF',
                              style: const TextStyle(
                                color: kPrimaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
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

// --- Info Page Main Widget ---
class InfoPage extends StatelessWidget {
  const InfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: kPrimaryColor),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'DineDash',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Menu',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home, color: kPrimaryColor),
              title: const Text('Home'),
              onTap: () {
                Navigator.pushReplacementNamed(context, '/');
              },
            ),
            ListTile(
              leading: const Icon(Icons.restaurant_menu, color: kPrimaryColor),
              title: const Text('Dishes'),
              onTap: () {
                Navigator.pushReplacementNamed(context, '/dishes');
              },
            ),
            ListTile(
              leading: const Icon(Icons.info, color: kPrimaryColor),
              title: const Text('Info'),
              onTap: () {
                Navigator.pushReplacementNamed(context, '/info');
              },
            ),
            ListTile(
              leading: const Icon(Icons.person, color: kPrimaryColor),
              title: Text(
                SessionManager.isLoggedIn
                    ? SessionManager.firstName
                    : 'Profile',
              ),
              onTap: () {
                if (SessionManager.isLoggedIn) {
                  Navigator.pushNamed(context, '/profile');
                } else {
                  Navigator.pushNamed(context, '/signup');
                }
              },
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          // --- Main scrollable content ---
          Positioned.fill(
            top: 100, 
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // --- Info Section with padding ---
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 64 : 16,
                      vertical: 40,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.13),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      height: isWide ? 450 : null,
                      child:
                          isMobile
                              // --- Mobile: Column layout ---
                              ? Column(
                                children: [
                                  // Restaurant Info Section
                                  Container(
                                    decoration: const BoxDecoration(
                                      color: kPrimaryColor,
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(32),
                                        topRight: Radius.circular(32),
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(32),
                                    width: double.infinity,
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: const [
                                          Text(
                                            'About DineDash',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 26,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          SizedBox(height: 18),
                                          Text(
                                            'DineDash is a modern Cameroonian restaurant located in Buea, founded in 2022. We are passionate about delivering authentic flavors and a memorable dining experience. Our talented chef, Munoh Nguchi, leads a dedicated team to serve you the best of local and African cuisine. Whether you dine in or order delivery, we guarantee fresh, delicious meals every time.',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              height: 1.5,
                                            ),
                                            textAlign: TextAlign.center,
                                            maxLines: 5,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          SizedBox(height: 18),
                                          Text(
                                            'Location: Buea, Cameroon\n'
                                            'Founded: 2022\n'
                                            'Chef: Chef Divine Ngong\n'
                                            'Cuisine: Cameroonian & African\n'
                                            'Open Hours: 8:00am - 10:00pm\n'
                                            'Contact: +237 6 77 00 00 00\n'
                                            'Email: info@dinedash.cm',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              height: 1.6,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Chef Image Section
                                  ClipRRect(
                                    borderRadius: const BorderRadius.only(
                                      bottomLeft: Radius.circular(32),
                                      bottomRight: Radius.circular(32),
                                    ),
                                    child: Image.asset(
                                      'assets/images/cheff_munoh.JPEG',
                                      width: double.infinity,
                                      height: 220,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ],
                              )
                              // --- Wide: Row layout ---
                              : IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // --- Left Side: Restaurant Info ---
                                    Expanded(
                                      flex: 2,
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          color: kPrimaryColor,
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(32),
                                            bottomLeft: Radius.circular(32),
                                          ),
                                        ),
                                        padding: const EdgeInsets.all(32),
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: const [
                                              Text(
                                                'About DineDash',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 26,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                              SizedBox(height: 18),
                                              Text(
                                                'DineDash is a modern Cameroonian restaurant located in Buea, founded in 2022. We are passionate about delivering authentic flavors and a memorable dining experience. Our talented chef, Munoh Nguchi, leads a dedicated team to serve you the best of local and African cuisine. Whether you dine in or order delivery, we guarantee fresh, delicious meals every time.',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  height: 1.5,
                                                ),
                                                textAlign: TextAlign.center,
                                                maxLines: 5,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              SizedBox(height: 18),
                                              Text(
                                                'Location: Buea, Cameroon\n'
                                                'Founded: 2022\n'
                                                'Chef: Chef Divine Ngong\n'
                                                'Cuisine: Cameroonian & African\n'
                                                'Open Hours: 8:00am - 10:00pm\n'
                                                'Contact: +237 6 77 00 00 00\n'
                                                'Email: info@dinedash.cm',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  height: 1.6,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    // --- Right Side: Chef Image (cover whole container) ---
                                    Expanded(
                                      flex: 2,
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.only(
                                          topRight: Radius.circular(32),
                                          bottomRight: Radius.circular(32),
                                        ),
                                        child: Image.asset(
                                          'assets/images/cheff_munoh.jpeg',
                                          width: double.infinity,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                    ),
                  ),
                  // --- Our Staff Section ---
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 64 : 16,
                      vertical: 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          'Our Staff',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 28),
                        // --- Staff Grid (2 rows, 3 columns) ---
                        Center(
                          child: SizedBox(
                            width: isWide ? 900 : double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 32,
                              runSpacing: 32,
                              children: List.generate(_staffList.length, (
                                index,
                              ) {
                                final staff = _staffList[index];
                                return _StaffCard(
                                  name: staff['name'],
                                  image: staff['image'],
                                  age: staff['age'],
                                  region: staff['region'],
                                  years: staff['years'],
                                );
                              }),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // --- Footer section OUTSIDE the padding ---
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

// --- Staff Data List ---
final List<Map<String, dynamic>> _staffList = [
  {
    'name': 'Ngwa Pius',
    'image': 'assets/images/customer1.jpg',
    'age': 28,
    'region': 'North West',
    'years': 2,
  },
  {
    'name': 'Mbua Roland',
    'image': 'assets/images/customer2.JPEG',
    'age': 32,
    'region': 'South West',
    'years': 3,
  },
  {
    'name': 'Tabe Blanche',
    'image': 'assets/images/customer3.jpeg',
    'age': 25,
    'region': 'Littoral',
    'years': 1,
  },
  {
    'name': 'Fonyuy Elvis',
    'image': 'assets/images/customer4.jpeg',
    'age': 30,
    'region': 'West',
    'years': 4,
  },
  {
    'name': 'Neba James',
    'image': 'assets/images/customer5.jpeg',
    'age': 27,
    'region': 'Centre',
    'years': 2,
  },
  {
    'name': 'Achu Mercy',
    'image': 'assets/images/customer6.jpeg',
    'age': 29,
    'region': 'East',
    'years': 3,
  },
];

// --- Staff Card Widget ---
class _StaffCard extends StatefulWidget {
  final String name;
  final String image;
  final int age;
  final String region;
  final int years;

  const _StaffCard({
    required this.name,
    required this.image,
    required this.age,
    required this.region,
    required this.years,
  });

  @override
  State<_StaffCard> createState() => _StaffCardState();
}

class _StaffCardState extends State<_StaffCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: isWide ? 220 : 150,
        height: isWide ? 180 : 130,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          image: DecorationImage(
            image: AssetImage(widget.image),
            fit: BoxFit.cover,
            colorFilter:
                !_hovering
                    ? ColorFilter.mode(
                      Colors.black.withOpacity(0.45),
                      BlendMode.darken,
                    )
                    : null,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.13),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child:
            !_hovering
                ? Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Staff name in green
                      Text(
                        widget.name,
                        style: const TextStyle(
                          color: kPrimaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Age: ${widget.age}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'Region: ${widget.region}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'Years: ${widget.years}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                )
                : null,
      ),
    );
  }
}

// --- Footer Section (reuse from home page, full width) ---
class FooterSection extends StatelessWidget {
  const FooterSection();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isWide = width > 700;
    return Container(
      width: double.infinity,
      color: const Color(0xFF232323),
      padding: EdgeInsets.symmetric(vertical: isWide ? 40 : 32, horizontal: 0),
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
