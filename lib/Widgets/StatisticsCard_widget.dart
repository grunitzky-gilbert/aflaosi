import "package:flutter/material.dart";
class StatisticsCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const StatisticsCard({super.key, required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Expanded(
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            boxShadow: [
              BoxShadow(
                color: Colors.deepPurple.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 1,
                offset: const Offset(1, 1), // changes position of shadow
              ),
            ],
          ),
          child: Column(
              children: [
                Text(count.toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                Text(label, style: const TextStyle(color:Colors.white)),
              ],
            ),
        ),
    );
  }
}