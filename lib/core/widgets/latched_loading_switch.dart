import 'package:flutter/material.dart';

class LatchedLoadingSwitch extends StatefulWidget {
  final bool waiting;
  final Widget placeholder;
  final Widget child;

  const LatchedLoadingSwitch({
    super.key,
    required this.waiting,
    required this.placeholder,
    required this.child,
  });

  @override
  State<LatchedLoadingSwitch> createState() => _LatchedLoadingSwitchState();
}

class _LatchedLoadingSwitchState extends State<LatchedLoadingSwitch> {
  bool _ready = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.waiting) _ready = true;

    return _ready ? widget.child : widget.placeholder;
  }
}
