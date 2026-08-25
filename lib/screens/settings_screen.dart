import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../providers/journal_provider.dart';
import '../services/storage_service.dart';
import 'pin_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _currentPin;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final pin = await StorageService().getPin();
    if (!mounted) return;
    setState(() {
      _currentPin = pin;
    });
  }

  void _togglePinLock() async {
    if (_isNavigating) return;
    setState(() => _isNavigating = true);
    
    try {
      if (_currentPin == null) {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PinScreen(mode: PinMode.setup)),
        );
        if (mounted) await _loadPin();
      } else {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PinScreen(mode: PinMode.remove, savedPin: _currentPin)),
        );
        if (mounted) await _loadPin();
      }
    } finally {
      if (mounted) {
        setState(() => _isNavigating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasPin = _currentPin != null;

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        ListTile(
          title: const Text('About TaskPulse', style: TextStyle(color: Colors.white)),
          subtitle: const Text('Version 1.0.0', style: TextStyle(color: Colors.white70)),
          leading: const Icon(Icons.info, color: Colors.white),
          onTap: () {},
        ),
        ListTile(
          title: const Text('Privacy Policy', style: TextStyle(color: Colors.white)),
          leading: const Icon(Icons.privacy_tip, color: Colors.white),
          onTap: () {},
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16.0),
          child: Divider(color: Colors.white24),
        ),
        const Padding(
          padding: EdgeInsets.only(left: 16.0, bottom: 8.0),
          child: Text(
            'Security',
            style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
        ListTile(
          title: const Text('App Lock (PIN)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          subtitle: Text(hasPin ? 'Passcode is enabled' : 'Passcode is disabled', style: const TextStyle(color: Colors.white70)),
          leading: Icon(hasPin ? Icons.lock : Icons.lock_open, color: hasPin ? const Color(0xFF81D4A3) : Colors.white),
          trailing: IgnorePointer(
            child: Switch(
              value: hasPin,
              activeColor: const Color(0xFF81D4A3),
              onChanged: (val) {},
            ),
          ),
          onTap: _togglePinLock,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16.0),
          child: Divider(color: Colors.white24),
        ),
        const Padding(
          padding: EdgeInsets.only(left: 16.0, bottom: 8.0),
          child: Text(
            'Developer / Testing Tools',
            style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
        ListTile(
          title: const Text('Load Sample Data', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          subtitle: const Text('Generates fake activity and past journal entries', style: TextStyle(color: Colors.white70)),
          leading: const Icon(Icons.auto_graph, color: Color(0xFFF76B7C)),
          onTap: () {
            Provider.of<HabitProvider>(context, listen: false).injectDummyData();
            Provider.of<JournalProvider>(context, listen: false).injectDummyJournalData();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Sample data injected! Check your Overview and Journal tabs.')),
            );
          },
        ),
        ListTile(
          title: const Text('Clear All Data', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          leading: const Icon(Icons.delete_forever, color: Colors.redAccent),
          onTap: () {
            Provider.of<HabitProvider>(context, listen: false).clearAllHabits();
            Provider.of<JournalProvider>(context, listen: false).clearJournal();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('All data cleared.')),
            );
          },
        ),
      ],
    );
  }
}
