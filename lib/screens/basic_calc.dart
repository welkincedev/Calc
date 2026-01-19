import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/history_item.dart';

class BasicCalc extends StatefulWidget {
  const BasicCalc({super.key});

  @override
  State<BasicCalc> createState() => _BasicCalcState();
}

class _BasicCalcState extends State<BasicCalc> {
  String expression = '';
  String result = '';

  // ----------- Buttons Layout -----------
  final List<String> buttons = [
    'C',
    'CE',
    '÷',
    '×',
    '7',
    '8',
    '9',
    '-',
    '4',
    '5',
    '6',
    '+',
    '1',
    '2',
    '3',
    '=',
    '0',
    '.',
  ];

  // ----------- Save History -----------
  Future<void> saveHistory(String exp, String res) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('history') ?? [];
    list.add(jsonEncode(HistoryItem(exp, res).toJson()));
    await prefs.setStringList('history', list);
  }

  // ----------- Button Tap Handler -----------
  void onButtonTap(String value) async {
    setState(() {
      if (value == 'C') {
        expression = '';
        result = '';
      } else if (value == 'CE') {
        if (expression.isNotEmpty) {
          // Remove last "entry" only
          expression = expression.substring(0, expression.length - 1);
        }
      } else if (value == '=') {
        try {
          final parser = Parser();
          final exp = parser.parse(
            expression.replaceAll('×', '*').replaceAll('÷', '/'),
          );
          final eval = exp.evaluate(EvaluationType.REAL, ContextModel());
          result = eval.toString();
          saveHistory(expression, result);
        } catch (e) {
          result = 'Error';
        }
      } else {
        expression += value;
      }
    });
  }

  // ----------- Calculator Button Widget -----------
  Widget calcButton(String text) {
    final isOperator = ['+', '-', '×', '÷'].contains(text);
    final isClear = ['C', 'CE'].contains(text);
    final isEquals = text == '=';

    return GestureDetector(
      onTap: () => onButtonTap(text),
      child: Container(
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: isClear
                ? [Colors.redAccent, Colors.deepOrange]
                : isOperator
                ? [Colors.deepPurple, Colors.purpleAccent]
                : [Colors.grey.shade900, Colors.grey.shade800],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 6,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            fontSize: isEquals ? 28 : 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // ----------- Display Widget -----------
  Widget displayWidget() {
    return Container(
      padding: const EdgeInsets.all(16),
      alignment: Alignment.bottomRight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            expression,
            style: const TextStyle(fontSize: 28, color: Colors.white70),
          ),
          const SizedBox(height: 10),
          Text(
            result,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // ----------- Grid Buttons Widget -----------
  Widget buttonGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: buttons.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
      ),
      itemBuilder: (_, index) => calcButton(buttons[index]),
    );
  }

  // ----------- Show History Modal -----------
  Future<void> showHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('history') ?? [];
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Container(
          color: const Color(0xFF121212),
          child: ListView(
            children: list.reversed.map((e) {
              final item = HistoryItem.fromJson(jsonDecode(e));
              return ListTile(
                title: Text(
                  item.expression,
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  item.result,
                  style: const TextStyle(color: Colors.white70),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // ----------- UI Build -----------
  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Calc V2'),
        backgroundColor: Colors.black,
        actions: [
          IconButton(icon: const Icon(Icons.history), onPressed: showHistory),
        ],
      ),
      body: Column(
        children: [
          // Display area
          Expanded(flex: 2, child: displayWidget()),

          // Button Grid
          Expanded(flex: 5, child: buttonGrid()),
        ],
      ),
    );
  }
}
