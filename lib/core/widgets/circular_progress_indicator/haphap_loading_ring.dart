import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HapHapLoadingRing extends StatefulWidget {
  const HapHapLoadingRing({super.key, required this.size, required this.label});

  final double size;
  final String label;

  @override
  State<HapHapLoadingRing> createState() => _HapHapLoadingRingState();
}

class _HapHapLoadingRingState extends State<HapHapLoadingRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotation;

  @override
  void initState() {
    super.initState();
    _rotation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..repeat();
  }

  @override
  void dispose() {
    _rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: RotationTransition(
        turns: _rotation,
        child: SvgPicture.asset(
          'assets/icons/common/icn_pull_refresh.svg',
          semanticsLabel: widget.label,
        ),
      ),
    );
  }
}
