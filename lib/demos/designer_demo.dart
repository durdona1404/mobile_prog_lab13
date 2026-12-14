import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);
  bool _liked = false;

  StateMachineController? _riveController;
  SMIBool? _boolInput;
  SMITrigger? _triggerInput;
  String _inputLabel = 'Trigger state machine';

  @override
  void dispose() {
    _lottie.dispose();
    _riveController?.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    if (_liked) {
      _lottie.forward();
    } else {
      _lottie.reverse();
    }
  }

  void _onRiveInit(Artboard artboard) {
    final smName = artboard.stateMachines.isNotEmpty
        ? artboard.stateMachines.first.name
        : 'bumpy';
    final controller = StateMachineController.fromArtboard(artboard, smName);
    if (controller == null) return;

    artboard.addController(controller);
    _riveController = controller;

    // Drives the first bool or trigger input via findInput (T19).
    // You can also replace input.name with your file's exact input name (e.g. 'bump').
    for (final input in controller.inputs) {
      if (input is SMIBool) {
        _boolInput = controller.findInput<bool>(input.name) as SMIBool?;
        _inputLabel = 'Toggle "${input.name}"';
        break;
      } else if (input is SMITrigger) {
        _triggerInput = controller.findInput<bool>(input.name) as SMITrigger?;
        _inputLabel = 'Fire "${input.name}"';
        break;
      }
    }
    if (mounted) setState(() {});
  }

  void _driveRiveInput() {
    if (_boolInput != null) {
      setState(() => _boolInput!.value = !_boolInput!.value);
    } else if (_triggerInput != null) {
      _triggerInput!.fire();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie like button (tap to play forward / reverse)'),
          const SizedBox(height: 8),
          Center(
            child: GestureDetector(
              onTap: _toggleLike,
              child: Lottie.asset(
                'assets/lottie/heart.json',
                controller: _lottie,
                height: 180,
                onLoaded: (composition) {
                  _lottie.duration = composition.duration;
                },
              ),
            ),
          ),
          Center(
            child: FilledButton(
              onPressed: _toggleLike,
              child: Text(_liked ? 'Unlike (reverse)' : 'Like (forward)'),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Rive: .riv asset with its own state machine'),
          const SizedBox(height: 8),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/vehicles.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: FilledButton(
              onPressed: (_boolInput != null || _triggerInput != null)
                  ? _driveRiveInput
                  : null,
              child: Text(_inputLabel),
            ),
          ),
        ],
      ),
    );
  }
}