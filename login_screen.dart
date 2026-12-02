import 'package:flutter/material.dart';
import '../models/server_account.dart';
import '../services/iptv_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  final bool isTv;

  const LoginScreen({super.key, required this.isTv});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkExistingSession();
  }

  Future<void> _checkExistingSession() async {
    final saved = await IptvService.getSavedAccount();
    if (saved != null && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(account: saved, isTv: widget.isTv),
        ),
      );
    }
  }

  Future<void> _handleLogin() async {
    final user = _userController.text.trim();
    final pass = _passController.text.trim();
    if (user.isEmpty || pass.isEmpty) {
      setState(() => _errorMessage = 'يرجى إدخال اسم المستخدم وكلمة المرور');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final account = await IptvService.autoLogin(user, pass);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (account != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(account: account, isTv: widget.isTv),
        ),
      );
    } else {
      // وضع تجريبي في حال عدم توفر اتصال بالسيرفر
      final demoAccount = ServerAccount(
        serverName: 'Bayram33Tv Demo Server',
        hostUrl: 'https://test-streams.mux.dev',
        username: user,
        password: pass,
        expiryDate: 'اشتراك تجريبي',
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(account: demoAccount, isTv: widget.isTv),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = widget.isTv ? 520.0 : 420.0;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Card(
              color: const Color(0xFF171424),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Colors.white12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.live_tv_rounded,
                        size: 64, color: Color(0xFF00E5FF)),
                    const SizedBox(height: 12),
                    const Text(
                      'Bayram33Tv AI',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.isTv
                          ? 'وضع شاشات Android TV (التحكم بالريموت)'
                          : 'وضع أجهزة الموبايل والتابلت',
                      style: const TextStyle(color: Colors.white60, fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _userController,
                      decoration: const InputDecoration(
                        labelText: 'اسم المستخدم (Username)',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'كلمة المرور (Password)',
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7C4DFF),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _isLoading ? null : _handleLogin,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.login),
                        label: Text(
                          _isLoading ? 'جاري الاتصال بالسيرفر...' : 'تسجيل الدخول',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
