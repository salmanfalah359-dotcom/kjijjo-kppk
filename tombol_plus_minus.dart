import 'package:flutter/material.dart';

class PlusMinusButtons extends StatelessWidget {
  final VoidCallback deleteQuantity;
  final VoidCallback addQuantity;
  final String text;

  const PlusMinusButtons({
    // Gunakan const constructor agar lebih efisien
    super.key,
    required this.addQuantity,
    required this.deleteQuantity,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: deleteQuantity,
          icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
        ),
        Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
        IconButton(
          onPressed: addQuantity,
          icon: const Icon(Icons.add_circle_outline, color: Color(0xFF556B2F)),
        ),
      ],
    );
  }
}
