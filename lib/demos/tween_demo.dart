import 'dart:math' as math;
import 'package:flutter/material.dart';

class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  double _target = 0;
  Curve _curve = Curves.linear;

  static const _curves = <String, Curve>{
    'linear': Curves.linear,
    'easeIn': Curves.easeIn,
    'easeOutCubic': Curves.easeOutCubic,
    'elasticOut': Curves.elasticOut,
    'bounceOut': Curves.bounceOut,
  };

  void _run([Curve? curve]) {
    setState(() {
      if (curve != null) _curve = curve;
      _target = _target == 0 ? 1 : 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tween animation')),
      body: Center(
        // T6: ColorTween behind the logo
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(
            begin: Colors.grey,
            end: _target == 1 ? Colors.teal : Colors.grey,
          ),
          duration: const Duration(seconds: 1),
          curve: _curve,
          builder: (context, color, child) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 96, vertical: 32),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(24),
            ),
            child: child,
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _target),
            duration: const Duration(seconds: 1),
            curve: _curve,
            builder: (context, value, child) => Transform.translate(
              offset: Offset(value * 160 - 80, 0),
              child: Transform.rotate(
                angle: value * 2 * math.pi,
                child: child,
              ),
            ),
            child: const FlutterLogo(size: 80),
          ),
        ),
      ),
      // T6: Curve DropdownButton replacing the two buttons
      floatingActionButton: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButton<Curve>(
              value: _curve,
              underline: const SizedBox.shrink(),
              items: [
                for (final entry in _curves.entries)
                  DropdownMenuItem(
                    value: entry.value,
                    child: Text(entry.key),
                  ),
              ],
              onChanged: (selected) {
                if (selected != null) _run(selected);
              },
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _run,
              child: const Text('Run'),
            ),
          ],
        ),
      ),
    );
  }
}