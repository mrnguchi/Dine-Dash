import 'package:flutter/material.dart';
import '../database/db_helper.dart'; // Import your db_helper
import 'package:dine_dash/global/session_manager.dart';

// --- App Primary Color ---
const Color kPrimaryColor = Color(0xFF84B750);

// --- Login Page Main Widget ---
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // --- Controllers for email and password fields ---
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // --- State for password visibility ---
  bool _showPassword = false;

  // --- Login logic using sqflite ---
  void _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // Check if user exists with given email and password
    final user = await DatabaseHelper.instance.getUser(email, password);

    if (user != null) {
      // Login successful
      SessionManager.setUser(user); // <-- Set session here
      Navigator.pushReplacementNamed(context, '/');
    } else {
      // Login failed
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid email or password.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    // --- Dispose controllers to free resources ---
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // --- Responsive breakpoint for wide screens ---
    final isWide = MediaQuery.of(context).size.width > 900;
    final double containerWidth = isWide ? 700 : double.infinity;
    final double? containerHeight = isWide ? 480 : null;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: 64,
            horizontal: isWide ? 64 : 12,
          ),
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
              child: isWide
                  ? Row(
                      children: [
                        // --- Left Green Section: Welcome message ---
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
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: const [
                                    Text(
                                      'Welcome Back!',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 28,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(height: 18),
                                    Text(
                                      'Log in to continue your delicious journey with Dine Dash.',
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
                        // --- Right Form Section: Login form ---
                        Expanded(
                          flex: 3,
                          child: _LoginForm(
                            emailController: _emailController,
                            passwordController: _passwordController,
                            showPassword: _showPassword,
                            onTogglePassword: () => setState(
                              () => _showPassword = !_showPassword,
                            ),
                            onLogin: _login,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        // --- Mobile: Top Green Section ---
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
                                'Welcome Back!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 26,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 14),
                              Text(
                                'Log in to continue your delicious journey with Dine Dash.',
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
                        // --- Mobile: Login Form ---
                        _LoginForm(
                          emailController: _emailController,
                          passwordController: _passwordController,
                          showPassword: _showPassword,
                          onTogglePassword: () => setState(
                            () => _showPassword = !_showPassword,
                          ),
                          onLogin: _login,
                          isMobile: true,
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

// --- Login Form Widget (used for both desktop and mobile) ---
class _LoginForm extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool showPassword;
  final VoidCallback onTogglePassword;
  final VoidCallback onLogin;
  final bool isMobile;

  const _LoginForm({
    required this.emailController,
    required this.passwordController,
    required this.showPassword,
    required this.onTogglePassword,
    required this.onLogin,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    // --- Responsive field width ---
    final double fieldWidth = isMobile ? double.infinity : 320;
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
              // --- Logo and "Login" title ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/logo.png', width: 48, height: 48),
                  const SizedBox(width: 12),
                  const Text(
                    'Login',
                    style: TextStyle(
                      color: kPrimaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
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
              const SizedBox(height: 14),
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
              const SizedBox(height: 22),
              // --- Login Button ---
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
                  onPressed: onLogin,
                  child: const Text('Login'),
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
              // --- Google Login Button ---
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
                  label: const Text('Login with Google'),
                ),
              ),
              const SizedBox(height: 10),
              // --- iCloud Login Button ---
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
                  label: const Text('Login with iCloud'),
                ),
              ),
              const SizedBox(height: 18),
              // --- Don't have an account? Signup (with green, bold Signup) ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: SizedBox(
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          "Don't have an account? ",
                          style: TextStyle(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/signup');
                        },
                        child: const Text(
                          "Signup",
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
