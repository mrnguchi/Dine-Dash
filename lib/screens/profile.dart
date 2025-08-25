import 'package:flutter/material.dart';
import 'package:dine_dash/global/session_manager.dart';
import 'package:dine_dash/global/cart_manager.dart';
import 'package:dine_dash/database/db_helper.dart'; 
const Color kPrimaryColor = Color(0xFF84B750);

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  String? _fullName;
  String? _email;
  String? _phone;
  bool _editing = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  // Fetch user info from DB using SessionManager.userId
  Future<void> _loadUserInfo() async {
    if (SessionManager.userId != null) {
      final user = await DatabaseHelper.instance.getUserById(SessionManager.userId!);
      if (user != null) {
        setState(() {
          _fullName = user['fullName'];
          _email = user['email'];
          _phone = user['phone'];
          _loading = false;
        });
      }
    }
  }

  // Update user info in DB and SessionManager
  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      await DatabaseHelper.instance.updateUser({
        'id': SessionManager.userId,
        'fullName': _fullName,
        'email': _email,
        'phone': _phone,
      });
      SessionManager.fullName = _fullName;
      SessionManager.email = _email;
      SessionManager.phone = _phone;
      setState(() {
        _editing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated!'),
          backgroundColor: kPrimaryColor,
        ),
      );
    }
  }

  void _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.red), 
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor, 
              foregroundColor: Colors.white, 
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      // Clear session
      SessionManager.userId = null;
      SessionManager.fullName = null;
      SessionManager.email = null;
      SessionManager.phone = null;
      // Optionally clear cart
      cartManager.clear();
      // Navigate to login or home
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const _ResponsiveDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- Top Bar ---
            Container(height: 70, width: double.infinity, color: kPrimaryColor),
            // --- Floating Navigation Bar ---
            const _FloatingNavBar(),
            // --- Profile Section ---
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 64 : 16,
                vertical: 40,
              ),
              child: Center(
                child: Container(
                  width: isWide ? 700 : double.infinity,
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
                  child: _loading
                      ? const Padding(
                          padding: EdgeInsets.all(48.0),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: kPrimaryColor,
                            ),
                          ),
                        )
                      : Column(
                          children: [
                            // --- Profile Header with Avatar ---
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 32),
                              child: Column(
                                children: [
                                  CircleAvatar(
                                    radius: 54,
                                    backgroundColor: kPrimaryColor.withOpacity(0.15),
                                    backgroundImage: const AssetImage(
                                      'assets/images/profile_avatar.png',
                                    ),
                                    child: Align(
                                      alignment: Alignment.bottomRight,
                                      child: IconButton(
                                        icon: const Icon(Icons.edit, color: kPrimaryColor),
                                        onPressed: () {
                                          setState(() {
                                            _editing = true;
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Text(
                                    _fullName ?? 'Your Name',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 26,
                                      color: kPrimaryColor,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _email ?? 'your@email.com',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _phone ?? '+237 6 00 00 00 00',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 1, thickness: 1),
                            // --- Editable Profile Form ---
                            Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: _editing
                                  ? Form(
                                      key: _formKey,
                                      child: Column(
                                        children: [
                                          TextFormField(
                                            initialValue: _fullName,
                                            decoration: const InputDecoration(
                                              labelText: 'Full Name',
                                              border: OutlineInputBorder(),
                                            ),
                                            validator: (val) => val == null || val.isEmpty
                                                ? 'Enter your name'
                                                : null,
                                            onSaved: (val) => _fullName = val,
                                          ),
                                          const SizedBox(height: 18),
                                          TextFormField(
                                            initialValue: _email,
                                            decoration: const InputDecoration(
                                              labelText: 'Email',
                                              border: OutlineInputBorder(),
                                            ),
                                            validator: (val) => val == null || val.isEmpty
                                                ? 'Enter your email'
                                                : null,
                                            onSaved: (val) => _email = val,
                                          ),
                                          const SizedBox(height: 18),
                                          TextFormField(
                                            initialValue: _phone,
                                            decoration: const InputDecoration(
                                              labelText: 'Phone',
                                              border: OutlineInputBorder(),
                                            ),
                                            validator: (val) => val == null || val.isEmpty
                                                ? 'Enter your phone'
                                                : null,
                                            onSaved: (val) => _phone = val,
                                          ),
                                          const SizedBox(height: 24),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                              TextButton(
                                                onPressed: () {
                                                  setState(() {
                                                    _editing = false;
                                                  });
                                                },
                                                child: const Text('Cancel'),
                                              ),
                                              const SizedBox(width: 12),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: kPrimaryColor,
                                                  foregroundColor: Colors.white,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 32,
                                                    vertical: 14,
                                                  ),
                                                ),
                                                onPressed: _saveProfile,
                                                child: const Text('Save Changes'),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    )
                                  : Column(
                                      children: [
                                        ListTile(
                                          leading: const Icon(Icons.person, color: kPrimaryColor),
                                          title: const Text('Full Name'),
                                          subtitle: Text(_fullName ?? 'Your Name'),
                                        ),
                                        ListTile(
                                          leading: const Icon(Icons.email, color: kPrimaryColor),
                                          title: const Text('Email'),
                                          subtitle: Text(_email ?? 'your@email.com'),
                                        ),
                                        ListTile(
                                          leading: const Icon(Icons.phone, color: kPrimaryColor),
                                          title: const Text('Phone'),
                                          subtitle: Text(_phone ?? '+237 6 00 00 00 00'),
                                        ),
                                        const SizedBox(height: 24),
                                        // --- Logout Button ---
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 32,
                                              vertical: 14,
                                            ),
                                          ),
                                          onPressed: _logout,
                                          icon: const Icon(Icons.logout),
                                          label: const Text('Logout'),
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Floating Navigation Bar (reuse from other pages) ---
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
        ModalRoute.of(context)?.settings.name ?? '/profile';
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
                    active: currentRoute == '/',
                  ),
                  _NavBarButton(
                    label: 'Dishes',
                    route: '/dishes',
                    active: currentRoute == '/dishes',
                  ),
                  _NavBarButton(
                    label: 'Info',
                    route: '/info',
                    active: currentRoute == '/info',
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
                        builder: (context) => IconButton(
                          icon: const Icon(
                            Icons.menu,
                            color: kPrimaryColor,
                          ),
                          onPressed: () => Scaffold.of(context).openDrawer(),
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

// --- Cart Drawer Widget (reuse from other pages) ---
class _CartDrawer extends StatefulWidget {
  final List<Map<String, dynamic>> meals;
  final bool showSelection;

  const _CartDrawer({required this.meals, this.showSelection = true});

  @override
  State<_CartDrawer> createState() => _CartDrawerState();
}

class _CartDrawerState extends State<_CartDrawer> {
  late Set<int> selectedIndexes;

  @override
  void initState() {
    super.initState();
    selectedIndexes = widget.showSelection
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
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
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
          child: Column(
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
                    icon: const Icon(Icons.close, color: Colors.black54),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              // --- Cart items section ---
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
                      final isSelected = selectedIndexes.contains(index);
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                        child: ListTile(
                          leading: Image.asset(
                            item['image'],
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                          ),
                          title: Text(item['name']),
                          subtitle: Text('${item['price']} XAF'),
                          trailing: widget.showSelection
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
              // --- Bottom row: Clear Cart, Total Price, and Pay Button (horizontally scrollable) ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8),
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
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        ),
                        onPressed: () {
                          cartManager.clear();
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.delete, color: Colors.white, size: 20),
                        label: const Text('Clear Cart'),
                      ),
                      const SizedBox(width: 12),
                      // --- Total price box ---
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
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
                      // --- Pay button ---
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                        onPressed: selectedIndexes.isEmpty
                            ? null
                            : () {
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
              ),
            ],
          ),
        );
      },
    );
  }
}

// --- Navigation Bar Button (reuse from other pages) ---
class _NavBarButton extends StatelessWidget {
  final String label;
  final String route;
  final bool active;

  const _NavBarButton({
    required this.label,
    required this.route,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: active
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
      child: TextButton(
        onPressed: () {
          if (ModalRoute.of(context)?.settings.name != route) {
            Navigator.pushReplacementNamed(context, route);
          }
        },
        child: Text(
          label,
          style: TextStyle(
            color: kPrimaryColor,
            fontWeight: FontWeight.w600,
            fontSize: 16,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }
}

// --- Responsive Drawer for Mobile Navigation (reuse from other pages) ---
class _ResponsiveDrawer extends StatelessWidget {
  const _ResponsiveDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: kPrimaryColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 48,
                  height: 48,
                ),
                const SizedBox(height: 8),
                const Text(
                  'DineDash',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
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
            title: const Text('Profile'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/profile');
            },
          ),
        ],
      ),
    );
  }
}