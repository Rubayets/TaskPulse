import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import 'pin_screen.dart'; 

class BootScreen extends StatefulWidget {
  const BootScreen({super.key});

  @override
  State<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends State<BootScreen> {
  @override
  void initState() {
    super.initState();
    _bootApp();
  }

  Future<void> _bootApp() async {
    final storage = StorageService();
    final hasSeenOnboarding = await storage.hasCompletedOnboarding();
    final appPin = await storage.getPin();
    
    // Artificial tiny delay for smooth visual transition during restart
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (!mounted) return;

    if (appPin != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => PinScreen(mode: PinMode.verify, savedPin: appPin)),
      );
    } else if (hasSeenOnboarding) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      Navigator.pushReplacementNamed(context, '/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF2B193D),
      body: Center(
        child: CircularProgressIndicator(
          color: Color(0xFFF76B7C),
        ),
      ),
    );
  }
}
