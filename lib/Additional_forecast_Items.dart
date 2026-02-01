import 'package:flutter/material.dart';

class Addtional_Forecast_Item extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const Addtional_Forecast_Item({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
        child: Column(
          children: [
            Icon(icon, size: 35, color: Colors.blue),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              maxLines: 2,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
