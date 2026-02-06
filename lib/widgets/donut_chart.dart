import 'package:flutter/material.dart';

class DonutChart extends StatelessWidget {
  final double percentage;
  final Color color;

  const DonutChart({
    super.key,
    required this.percentage,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: CircularProgressIndicator(
        value: percentage,
        strokeWidth: 14,
        backgroundColor: Colors.grey.shade200,
        color: color,
      ),
    );
  }
}
