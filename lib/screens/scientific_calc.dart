import 'package:flutter/material.dart';
import 'dart:math';

class ScientificCalculator extends StatelessWidget {
  const ScientificCalculator({super.key});

  double sinDeg(double x) => sin(x * pi / 180);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scientific Calculator')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Text('Functions Supported:', style: TextStyle(fontSize: 22)),
          SizedBox(height: 10),
          Text('• sin, cos, tan'),
          Text('• log, ln'),
          Text('• π, e'),
          Text('• Power (xʸ)'),
          SizedBox(height: 20),
          Text(
            'Full scientific keypad coming in next iteration.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
