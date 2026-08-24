import 'package:flutter/material.dart';
import 'glass_panel.dart';

class NumberPadDialog extends StatefulWidget {
  const NumberPadDialog({super.key, required this.initialValue, required this.onConfirm});
  final double initialValue;
  final Function(double) onConfirm;

  @override
  State<NumberPadDialog> createState() => _NumberPadDialogState();
}

class _NumberPadDialogState extends State<NumberPadDialog> {
  late String _currentText;

  @override
  void initState() {
    super.initState();
    _currentText = widget.initialValue % 1 == 0 
        ? widget.initialValue.toInt().toString() 
        : widget.initialValue.toString();
  }

  void _onKeyPress(String key) {
    setState(() {
      if (key == 'C') {
        _currentText = '0';
      } else if (key == '⌫') {
        if (_currentText.length > 1) {
          _currentText = _currentText.substring(0, _currentText.length - 1);
        } else {
          _currentText = '0';
        }
      } else if (key == '.') {
        if (!_currentText.contains('.')) {
          _currentText += '.';
        }
      } else {
        if (_currentText == '0') {
          _currentText = key;
        } else {
          _currentText += key;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassPanel(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _currentText,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 24),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                ...['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0', '⌫'].map((key) {
                  return _buildKey(key);
                }),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('CANCEL', style: TextStyle(color: Colors.white54)),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final val = double.tryParse(_currentText) ?? 0.0;
                      widget.onConfirm(val);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('CONFIRM'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildKey(String key) {
    return GestureDetector(
      onTap: () => _onKeyPress(key),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          key,
          style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
