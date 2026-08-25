import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/journal_provider.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final TextEditingController _controller = TextEditingController();
  int _wordCount = 0;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<JournalProvider>(context, listen: false);
    _controller.text = provider.getEntryForDate(DateTime.now());
    _updateWordCount(_controller.text);
  }

  void _updateWordCount(String text) {
    setState(() {
      _wordCount = text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;
    });
  }

  void _saveEntry() {
    if (_wordCount > 150) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please keep your entry under 150 words.'), backgroundColor: Colors.redAccent),
      );
      return;
    }
    Provider.of<JournalProvider>(context, listen: false).saveEntry(DateTime.now(), _controller.text);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Daily journal saved!'), backgroundColor: Colors.green),
    );
    FocusScope.of(context).unfocus();
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (_) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOverLimit = _wordCount > 150;
    
    // Watch for changes in the provider so the past entries list updates
    final provider = context.watch<JournalProvider>();
    final todayKey = DateTime.now().toIso8601String().substring(0, 10);
    
    // Filter out today's entry, keep only past entries that have content, sort descending
    final pastEntries = provider.entries.entries
        .where((e) => e.key != todayKey && e.value.trim().isNotEmpty)
        .toList()
      ..sort((a, b) => b.key.compareTo(a.key));

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Daily Reflection',
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Write a quick summary of your day. (Max 150 words)',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          
          // Fixed-height Editor Card for Today
          SizedBox(
            height: 230,
            child: Card(
              color: Colors.white.withOpacity(0.05),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: Colors.white.withOpacity(0.1), width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        maxLines: null,
                        keyboardType: TextInputType.multiline,
                        style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
                        decoration: const InputDecoration(
                          hintText: 'How did your habits go today? What are you grateful for?',
                          hintStyle: TextStyle(color: Colors.white38),
                          border: InputBorder.none,
                        ),
                        onChanged: _updateWordCount,
                      ),
                    ),
                    const Divider(color: Colors.white24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$_wordCount / 150 words',
                          style: TextStyle(
                            color: isOverLimit ? Colors.redAccent : Colors.white70,
                            fontWeight: isOverLimit ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF76B7C),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          onPressed: isOverLimit ? null : _saveEntry,
                          child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Past Entries Section
          if (pastEntries.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text('Previous Entries', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 60), // Keep clear of FAB
                itemCount: pastEntries.length,
                itemBuilder: (context, index) {
                  final entry = pastEntries[index];
                  return Card(
                    color: Colors.white.withOpacity(0.05),
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.white.withOpacity(0.05), width: 1),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatDate(entry.key),
                            style: const TextStyle(
                              color: Color(0xFFF76B7C),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            entry.value,
                            style: const TextStyle(color: Colors.white70, height: 1.5, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ] else ...[
             const SizedBox(height: 60), 
          ]
        ],
      ),
    );
  }
}
