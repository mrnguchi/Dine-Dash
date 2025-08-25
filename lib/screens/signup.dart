// --- Signup Page with Responsive Layout, Comments, and Annotations ---
import 'package:flutter/material.dart';
import 'package:dine_dash/global/session_manager.dart';
import '../database/db_helper.dart'; // Import your db_helper

// --- App Primary Color ---
const Color kPrimaryColor = Color(0xFF84B750);

// --- Signup Page Main Widget ---
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  // --- Controllers for each input field ---
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // --- State for password error and visibility toggles ---
  bool _showPasswordError = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _isLoading = false; // <-- Add loading state

  @override
  void dispose() {
    // --- Dispose controllers to free resources ---
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // --- Signup logic: checks if passwords match, shows error if not ---
  void _signup() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _showPasswordError = true;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _showPasswordError = false;
          });
        }
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Check if email already exists
    bool exists = await DatabaseHelper.instance.emailExists(
      _emailController.text.trim(),
    );
    if (exists) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email already registered. Please use another email.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Prepare user data
    final user = {
      'fullName': _fullNameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'address': _addressController.text.trim(),
      'password':
          _passwordController.text, // For production, hash the password!
    };

    try {
      int userId = await DatabaseHelper.instance.insertUser(user);
      user['id'] = userId.toString(); // Add id to user map as String
      SessionManager.setUser(user); // <-- Set session here
      setState(() {
        _isLoading = false;
      });
      Navigator.pushReplacementNamed(context, '/');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Signup failed. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- Responsive breakpoints ---
    final isWide = MediaQuery.of(context).size.width > 900; // Desktop/tablet
    final double containerWidth = isWide ? 800 : double.infinity;
    final double? containerHeight =
        isWide ? 780 : null; // Increased height for desktop to avoid overflow

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          // --- Responsive margin for left/right ---
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 12),
          child: Center(
            child: Container(
              width: containerWidth,
              height: containerHeight,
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
              // --- Desktop/Tablet: Row layout, Mobile: Column layout ---
              child:
                  isWide
                      ? Row(
                        children: [
                          // --- Left Section: Welcome message (Green background) ---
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
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24.0,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: const [
                                      Text(
                                        'Welcome to Dine Dash',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 28,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      SizedBox(height: 18),
                                      Text(
                                        'Join us for a taste adventure! Sign up and enjoy the best Cameroonian meals delivered fresh to your door.',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 17,
                                          height: 1.5,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // --- Right Section: Signup Form ---
                          Expanded(
                            flex: 3,
                            child: _SignUpForm(
                              fullNameController: _fullNameController,
                              phoneController: _phoneController,
                              emailController: _emailController,
                              addressController: _addressController,
                              passwordController: _passwordController,
                              confirmPasswordController:
                                  _confirmPasswordController,
                              showPasswordError: _showPasswordError,
                              onSignup: _signup,
                              showPassword: _showPassword,
                              showConfirmPassword: _showConfirmPassword,
                              onTogglePassword:
                                  () => setState(
                                    () => _showPassword = !_showPassword,
                                  ),
                              onToggleConfirmPassword:
                                  () => setState(
                                    () =>
                                        _showConfirmPassword =
                                            !_showConfirmPassword,
                                  ),
                              isLoading: _isLoading, // Pass loading state
                            ),
                          ),
                        ],
                      )
                      : Column(
                        children: [
                          // --- Mobile: Welcome message on top ---
                          Container(
                            decoration: const BoxDecoration(
                              color: kPrimaryColor,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(32),
                                topRight: Radius.circular(32),
                              ),
                            ),
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 32,
                              horizontal: 16,
                            ),
                            child: Column(
                              children: const [
                                Text(
                                  'Welcome to Dine Dash',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 26,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 14),
                                Text(
                                  'Join us for a taste adventure! Sign up and enjoy the best Cameroonian meals delivered fresh to your door.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    height: 1.5,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          // --- Mobile: Signup Form below ---
                          _SignUpForm(
                            fullNameController: _fullNameController,
                            phoneController: _phoneController,
                            emailController: _emailController,
                            addressController: _addressController,
                            passwordController: _passwordController,
                            confirmPasswordController:
                                _confirmPasswordController,
                            showPasswordError: _showPasswordError,
                            onSignup: _signup,
                            isMobile: true,
                            showPassword: _showPassword,
                            showConfirmPassword: _showConfirmPassword,
                            onTogglePassword:
                                () => setState(
                                  () => _showPassword = !_showPassword,
                                ),
                            onToggleConfirmPassword:
                                () => setState(
                                  () =>
                                      _showConfirmPassword =
                                          !_showConfirmPassword,
                                ),
                            isLoading: _isLoading, // Pass loading state
                          ),
                        ],
                      ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- Signup Form Widget (used for both desktop and mobile) ---
class _SignUpForm extends StatelessWidget {
  // --- Controllers and state passed from parent ---
  final TextEditingController fullNameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController addressController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool showPasswordError;
  final VoidCallback onSignup;
  final bool isMobile;
  final bool showPassword;
  final bool showConfirmPassword;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final bool isLoading; // <-- Add loading state

  const _SignUpForm({
    required this.fullNameController,
    required this.phoneController,
    required this.emailController,
    required this.addressController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.showPasswordError,
    required this.onSignup,
    this.isMobile = false,
    required this.showPassword,
    required this.showConfirmPassword,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    this.isLoading = false, // <-- Default value
  });

  @override
  Widget build(BuildContext context) {
    // --- Responsive field width ---
    final double fieldWidth = isMobile ? double.infinity : 340;
    const double fieldHeight = 42;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 24 : 40,
        horizontal: isMobile ? 16 : 40,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // --- Logo and "Sign Up" title ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/logo.png', width: 48, height: 48),
                  const SizedBox(width: 12),
                  const Text(
                    'Sign Up',
                    style: TextStyle(
                      color: kPrimaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // --- Full Name Field ---
              SizedBox(
                width: fieldWidth,
                height: fieldHeight,
                child: TextField(
                  controller: fullNameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Image.asset(
                        'assets/icons/user.png',
                        width: 20,
                        height: 20,
                      ),
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: kPrimaryColor,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 16,
                    ),
                  ),
                  cursorColor: kPrimaryColor,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
              const SizedBox(height: 12),
              // --- Phone Number Field ---
              SizedBox(
                width: fieldWidth,
                height: fieldHeight,
                child: TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Image.asset(
                        'assets/icons/phone.png',
                        width: 20,
                        height: 20,
                      ),
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: kPrimaryColor,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 16,
                    ),
                  ),
                  cursorColor: kPrimaryColor,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
              const SizedBox(height: 12),
              // --- Email Field ---
              SizedBox(
                width: fieldWidth,
                height: fieldHeight,
                child: TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Image.asset(
                        'assets/icons/email.png',
                        width: 20,
                        height: 20,
                      ),
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: kPrimaryColor,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 16,
                    ),
                  ),
                  cursorColor: kPrimaryColor,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
              const SizedBox(height: 12),
              // --- Address Field ---
              SizedBox(
                width: fieldWidth,
                height: fieldHeight,
                child: TextField(
                  controller: addressController,
                  decoration: InputDecoration(
                    labelText: 'Address',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Image.asset(
                        'assets/icons/gps.png',
                        width: 20,
                        height: 20,
                      ),
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: kPrimaryColor,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 16,
                    ),
                  ),
                  cursorColor: kPrimaryColor,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
              const SizedBox(height: 12),
              // --- Password Field with Eye Toggle ---
              SizedBox(
                width: fieldWidth,
                height: fieldHeight,
                child: TextField(
                  controller: passwordController,
                  obscureText: !showPassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Image.asset(
                        'assets/icons/padlock.png',
                        width: 20,
                        height: 20,
                      ),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        showPassword ? Icons.visibility : Icons.visibility_off,
                        color: kPrimaryColor,
                      ),
                      onPressed: onTogglePassword,
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: kPrimaryColor,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 16,
                    ),
                  ),
                  cursorColor: kPrimaryColor,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
              const SizedBox(height: 12),
              // --- Confirm Password Field with Eye Toggle and Error Highlight ---
              SizedBox(
                width: fieldWidth,
                height: fieldHeight,
                child: TextField(
                  controller: confirmPasswordController,
                  obscureText: !showConfirmPassword,
                  decoration: InputDecoration(
                    labelText: 'Confirm Password',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Image.asset(
                        'assets/icons/padlock.png',
                        width: 20,
                        height: 20,
                      ),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        showConfirmPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: showPasswordError ? Colors.red : kPrimaryColor,
                      ),
                      onPressed: onToggleConfirmPassword,
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: showPasswordError ? Colors.red : Colors.grey,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: showPasswordError ? Colors.red : Colors.grey,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: showPasswordError ? Colors.red : kPrimaryColor,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 16,
                    ),
                  ),
                  cursorColor: kPrimaryColor,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
              // --- Password mismatch error message ---
              if (showPasswordError)
                Padding(
                  padding: const EdgeInsets.only(top: 6.0, left: 4.0),
                  child: Row(
                    children: const [
                      Icon(Icons.error, color: Colors.red, size: 16),
                      SizedBox(width: 4),
                      Text(
                        "Passwords don't match",
                        style: TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              // --- Sign Up Button ---
              SizedBox(
                width: fieldWidth,
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  onPressed: isLoading ? null : onSignup,
                  child:
                      isLoading
                          ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                          : const Text('Sign Up'),
                ),
              ),
              const SizedBox(height: 20),
              // --- Divider with "or" ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Expanded(child: Divider(thickness: 1)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text('or'),
                  ),
                  Expanded(child: Divider(thickness: 1)),
                ],
              ),
              const SizedBox(height: 14),
              // --- Google Sign Up Button ---
              SizedBox(
                width: fieldWidth,
                height: 44,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: kPrimaryColor, width: 1),
                    ),
                    elevation: 0,
                  ),
                  icon: Image.asset(
                    'assets/icons/search.png',
                    width: 22,
                    height: 22,
                  ),
                  onPressed: () {},
                  label: const Text('Sign up with Google'),
                ),
              ),
              const SizedBox(height: 10),
              // --- iCloud Sign Up Button ---
              SizedBox(
                width: fieldWidth,
                height: 44,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: kPrimaryColor, width: 1),
                    ),
                    elevation: 0,
                  ),
                  icon: Image.asset(
                    'assets/icons/apple-logo.png',
                    width: 22,
                    height: 22,
                  ),
                  onPressed: () {},
                  label: const Text('Sign up with iCloud'),
                ),
              ),
              const SizedBox(height: 18),
              // --- Already have an account? Login
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: SizedBox(
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          "Already have an account? ",
                          style: TextStyle(fontSize: 15),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/login');
                        },
                        child: const Text(
                          "Login",
                          style: TextStyle(
                            color: kPrimaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 15.5,
                          ),
                        ),
                      ),
                    ],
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
