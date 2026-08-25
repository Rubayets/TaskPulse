import 'package:flutter/material.dart';
import '../services/storage_service.dart';

enum PinMode { setup, verify, remove }

class PinScreen extends StatefulWidget {
  final PinMode mode;
  final String? savedPin; 
  
  const PinScreen({super.key, required this.mode, this.savedPin});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String _enteredPin = '';
  String _setupFirstPin = '';
  bool _isConfirming = false;
  bool _hasError = false;

  void _onNumberTap(String num) {
    if (_enteredPin.length < 4) {
      setState(() {
        _enteredPin += num;
        _hasError = false;
      });
      if (_enteredPin.length == 4) {
        _processPin();
      }
    }
  }

  void _onDeleteTap() {
    if (_enteredPin.isNotEmpty) {
      setState(() {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
        _hasError = false;
      });
    }
  }

  void _processPin() async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return; // Prevent crashes if the user backed out

    if (widget.mode == PinMode.setup) {
      if (!_isConfirming) {
        setState(() {
          _setupFirstPin = _enteredPin;
          _enteredPin = '';
          _isConfirming = true;
        });
      } else {
        if (_enteredPin == _setupFirstPin) {
          await StorageService().savePin(_enteredPin);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN created successfully! Restarting...'), backgroundColor: Colors.green));
          
          await Future.delayed(const Duration(milliseconds: 400));
          if (!mounted) return;
          Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
        } else {
          setState(() {
            _enteredPin = '';
            _hasError = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PINs do not match. Try again.'), backgroundColor: Colors.redAccent));
        }
      }
    } else if (widget.mode == PinMode.verify) {
      if (_enteredPin == widget.savedPin) {
        Navigator.pushReplacementNamed(context, '/dashboard');
      } else {
        setState(() {
          _enteredPin = '';
          _hasError = true;
        });
      }
    } else if (widget.mode == PinMode.remove) {
      if (_enteredPin == widget.savedPin) {
        await StorageService().removePin();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN removed successfully! Restarting...'), backgroundColor: Colors.green));
        
        await Future.delayed(const Duration(milliseconds: 400));
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      } else {
        setState(() {
          _enteredPin = '';
          _hasError = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String title = 'Enter PIN';
    if (widget.mode == PinMode.setup) {
      title = _isConfirming ? 'Confirm PIN' : 'Create 4-Digit PIN';
    } else if (widget.mode == PinMode.remove) {
      title = 'Enter PIN to Remove';
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2B193D), Color(0xFF9E2A54)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: SizedBox(
              height: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
              child: Column(
                children: [
                  if (widget.mode != PinMode.verify)
                    Align(
                      alignment: Alignment.topLeft,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white, size: 32),
                        onPressed: () => Navigator.pop(context),
                      ),
                    )
                  else
                    const SizedBox(height: 48), 
                  
                  const Spacer(),
                  const Icon(Icons.lock_outline, color: Colors.white, size: 64),
                  const SizedBox(height: 24),
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: index < _enteredPin.length
                              ? Colors.white
                              : Colors.white.withOpacity(0.2),
                          border: _hasError ? Border.all(color: Colors.redAccent, width: 2) : null,
                        ),
                      );
                    }),
                  ),
                  if (_hasError)
                    const Padding(
                      padding: EdgeInsets.only(top: 16.0),
                      child: Text('Incorrect PIN', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                    ),
                  const Spacer(),
                  _buildKeypad(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    return Column(
      children: [
        _buildRow(['1', '2', '3']),
        _buildRow(['4', '5', '6']),
        _buildRow(['7', '8', '9']),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const SizedBox(width: 70, height: 70),
            _buildKey('0'),
            _buildDeleteKey(),
          ],
        ),
      ],
    );
  }

  Widget _buildRow(List<String> numbers) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: numbers.map((n) => _buildKey(n)).toList(),
    );
  }

  Widget _buildKey(String number) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: InkWell(
        onTap: () => _onNumberTap(number),
        borderRadius: BorderRadius.circular(35),
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.1),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteKey() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: InkWell(
        onTap: _onDeleteTap,
        borderRadius: BorderRadius.circular(35),
        child: SizedBox(
          width: 70,
          height: 70,
          child: const Center(
            child: Icon(Icons.backspace_outlined, color: Colors.white, size: 32),
          ),
        ),
      ),
    );
  }
}
