import "package:aflaosi/Widgets/StatisticsCard_widget.dart";
import "package:flutter/material.dart";

class StatisticsBar extends StatelessWidget {
  final int v_value;
  final int o_value;
  final int w_value;
  final int c_value;
  const StatisticsBar(
      {super.key,
      required this.v_value,
      required this.o_value,
      required this.c_value,
      required this.w_value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        StatisticsCard(
            label: 'Visitors', count: v_value, color: Colors.deepPurple),
        StatisticsCard(label: 'Phone', count: o_value, color: Colors.orange),
        StatisticsCard(label: 'WhatsApp', count: w_value, color: Colors.yellow),
        StatisticsCard(label: 'Chat', count: c_value, color: Colors.green),
      ],
    );
  }
}
