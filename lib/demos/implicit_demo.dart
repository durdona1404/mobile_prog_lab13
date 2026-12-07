import 'package:flutter/material.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              width: _big ? 220 : 100,
              height: _big ? 220 : 100,
              decoration: BoxDecoration(
                color: _big ? Colors.teal : Colors.orange,
                borderRadius: BorderRadius.circular(_big ? 48 : 8),
              ),
            ),
            const SizedBox(height: 16),
            // T4: AnimatedPadding with Curves.easeOutBack
            AnimatedPadding(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutBack,
              padding: EdgeInsets.symmetric(
                horizontal: _big ? 48 : 12,
                vertical: _big ? 16 : 4,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.teal.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                // T4: AnimatedAlign
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                  alignment:
                      _big ? Alignment.centerRight : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    // T4: AnimatedDefaultTextStyle
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 400),
                      style: TextStyle(
                        fontSize: _big ? 22 : 14,
                        fontWeight:
                            _big ? FontWeight.bold : FontWeight.normal,
                        color: _big ? Colors.teal.shade800 : Colors.black87,
                      ),
                      child: const Text('Aligned & styled'),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            AnimatedOpacity(
              opacity: _big ? 1.0 : 0.2,
              duration: const Duration(milliseconds: 400),
              child: const Text('Hello, motion!'),
            ),
            const SizedBox(height: 16),
            // T5: AnimatedSwitcher with fade + scale and ValueKey(_count)
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: Text(
                'Count: $_count',
                key: ValueKey(_count),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() {
          _big = !_big;
          _count++;
        }),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}