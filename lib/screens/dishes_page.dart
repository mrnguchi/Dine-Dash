import 'dart:ui';
import 'package:flutter/material.dart';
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
        ModalRoute.of(context)?.settings.name ?? '/dishes';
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


class _CartDrawer extends StatefulWidget {
  final List<Map<String, dynamic>> meals;
  final bool showSelection;

  const _CartDrawer({required this.meals, this.showSelection = true});

  @override
  State<_CartDrawer> createState() => _CartDrawerState();
}

class _CartDrawerState extends State<_CartDrawer> {
  late Set<int> selectedIndexes;
  int currentPage = 0; 

  // Delivery/Pickup selection state
  String deliveryType = 'delivery'; 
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

// --- Dishes Page Main Widget ---
class DishesPage extends StatefulWidget {
  const DishesPage({super.key});

  @override
  State<DishesPage> createState() => _DishesPageState();
}

class _DishesPageState extends State<DishesPage> {
  final List<Map<String, dynamic>> allDishes = [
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
    {
      'name': 'Koki Beans',
      'image': 'assets/images/koki.jpg',
      'price': 1800,
      'desc': 'Steamed black-eyed peas pudding, rich in palm oil and spices.',
      'rating': 4.3,
    },
    {
      'name': 'Achu & Yellow Soup',
      'image': 'assets/images/achu.jpg',
      'price': 4000,
      'desc': 'Pounded cocoyams with spicy yellow soup and assorted meats.',
      'rating': 4.6,
    },
    {
      'name': 'Ekwang',
      'image': 'assets/images/ekwang.jpg',
      'price': 3500,
      'desc':
          'Grated cocoyams wrapped in leaves, cooked with palm oil and fish.',
      'rating': 4.4,
    },
    {
      'name': 'Okro Soup',
      'image': 'assets/images/okro.jpg',
      'price': 2200,
      'desc': 'Slimy okro soup with beef, fish, and spices. Served with fufu.',
      'rating': 4.1,
    },
    {
      'name': 'Pepper Soup',
      'image': 'assets/images/pepper_soup.jpg',
      'price': 2500,
      'desc': 'Spicy broth with goat meat or fish, perfect for cold days.',
      'rating': 4.0,
    },
    {
      'name': 'Mbongo Tchobi',
      'image': 'assets/images/mbongo.jpg',
      'price': 3000,
      'desc': 'Black stew made with native spices and fish, a Bassa specialty.',
      'rating': 4.2,
    },
    {
      'name': 'Fried Plantains & Beans',
      'image': 'assets/images/plantains_beans.jpg',
      'price': 1800,
      'desc': 'Sweet fried plantains served with savory beans.',
      'rating': 4.5,
    },
    {
      'name': 'Egusi Pudding',
      'image': 'assets/images/egusi_pudding.jpg',
      'price': 2000,
      'desc': 'Steamed melon seed pudding, soft and flavorful.',
      'rating': 4.3,
    },
    {
      'name': 'Corn Chaff',
      'image': 'assets/images/corn_chaff.jpg',
      'price': 1800,
      'desc': 'Corn and beans cooked together with palm oil and spices.',
      'rating': 4.2,
    },
    {
      'name': 'Fufu Corn & Kati Kati',
      'image': 'assets/images/fufu_corn_katikati.jpg',
      'price': 3500,
      'desc': 'Fufu corn served with grilled chicken in palm oil sauce.',
      'rating': 4.7,
    },
    {
      'name': 'Water Fufu & Eru',
      'image': 'assets/images/water_fufu_eru.jpg',
      'price': 3200,
      'desc': 'Soft water fufu served with eru and assorted meats.',
      'rating': 4.6,
    },
    {
      'name': 'Poulet DG',
      'image': 'assets/images/poulet_dg.jpg',
      'price': 5000,
      'desc': 'Chicken cooked with plantains, carrots, and green beans.',
      'rating': 4.8,
    },
    {
      'name': 'Beans & Puff Puff',
      'image': 'assets/images/beans_puffpuff.jpg',
      'price': 1500,
      'desc': 'Sweet puff puff balls served with savory beans.',
      'rating': 4.4,
    },
    {
      'name': 'Chin Chin',
      'image': 'assets/images/chin_chin.jpg',
      'price': 1000,
      'desc': 'Crunchy fried dough snack, sweet and addictive.',
      'rating': 4.1,
    },
  ];

  int currentPage = 1;
  String searchQuery = '';

  List<Map<String, dynamic>> get filteredDishes {
    if (searchQuery.trim().isEmpty) return allDishes;
    return allDishes
        .where(
          (dish) =>
              dish['name'].toString().toLowerCase().contains(
                searchQuery.toLowerCase(),
              ) ||
              dish['desc'].toString().toLowerCase().contains(
                searchQuery.toLowerCase(),
              ),
        )
        .toList();
  }

  List<Map<String, dynamic>> get paginatedDishes {
    final start = (currentPage - 1) * 8;
    final end =
        (start + 8) > filteredDishes.length
            ? filteredDishes.length
            : (start + 8);
    return filteredDishes.sublist(start, end);
  }

  int get totalPages => (filteredDishes.length / 8).ceil();

  void goToPage(int page) {
    setState(() {
      currentPage = page;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;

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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 40 : 10,
                      vertical: 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        
                        Container(
                          height: 70,
                          width: double.infinity,
                          color: Colors.transparent,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Our Dishes',
                          style: TextStyle(
                            fontSize: isWide ? 28 : 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          onChanged: (val) {
                            setState(() {
                              searchQuery = val;
                              currentPage = 1;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Search for a dish...',
                            prefixIcon: const Icon(
                              Icons.search,
                              color: kPrimaryColor,
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 16,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final crossAxisCount =
                                isWide
                                    ? 4
                                    : constraints.maxWidth > 900
                                    ? 3
                                    : constraints.maxWidth > 600
                                    ? 2
                                    : 1;
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: paginatedDishes.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                    childAspectRatio: 3 / 3.8,
                                  ),
                              itemBuilder: (context, index) {
                                final dish = paginatedDishes[index];
                                return _MealCard(
                                  name: dish['name'],
                                  image: dish['image'],
                                  price: dish['price'],
                                  desc: dish['desc'],
                                  rating: dish['rating'],
                                );
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        if (totalPages > 1)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.chevron_left),
                                color: kPrimaryColor,
                                onPressed:
                                    currentPage > 1
                                        ? () => goToPage(currentPage - 1)
                                        : null,
                              ),
                              ...List.generate(
                                totalPages,
                                (index) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: GestureDetector(
                                    onTap: () => goToPage(index + 1),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                        horizontal: 16,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            currentPage == index + 1
                                                ? kPrimaryColor
                                                : Colors.transparent,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: kPrimaryColor,
                                        ),
                                      ),
                                      child: Text(
                                        '${index + 1}',
                                        style: TextStyle(
                                          color:
                                              currentPage == index + 1
                                                  ? Colors.white
                                                  : kPrimaryColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.chevron_right),
                                color: kPrimaryColor,
                                onPressed:
                                    currentPage < totalPages
                                        ? () => goToPage(currentPage + 1)
                                        : null,
                              ),
                            ],
                          ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                  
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
            Expanded(
              flex: 5,
              child: Padding(
                padding: EdgeInsets.fromLTRB(12, 12, 12, isMobile ? 32 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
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
                    _RatingStars(rating: widget.rating),
                    const Spacer(),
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
                        // --- Order Now button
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
                        // --- Add to Cart Button 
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
                                // <-- use cartManager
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

// --- Rating Stars Widget (reuse from home page) ---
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

// --- Responsive Drawer (reuse from home page, update for profile logic) ---
class _ResponsiveDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final String currentRoute = ModalRoute.of(context)?.settings.name ?? '/';
    final int cartCount = cartManager.count;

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
          // Profile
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
    return Container(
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
      child: ListTile(
        title: Text(
          label,
          style: TextStyle(
            color: kPrimaryColor,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        onTap: () {
          Navigator.pop(context);
          Navigator.pushReplacementNamed(context, route);
        },
      ),
    );
  }
}

// --- Footer Section (reuse from home page) ---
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
