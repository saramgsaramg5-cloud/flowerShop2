import 'package:flutter/material.dart';
import '../theme.dart';

class QuantitySelector extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final double size;

  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(size / 2),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decrement
          _buildButton(
            icon: Icons.remove,
            onTap: onDecrement,
            isEnabled: quantity > 1,
          ),

          // Value
          Container(
            constraints: BoxConstraints(minWidth: size + 8),
            alignment: Alignment.center,
            child: Text(
              '$quantity',
              style: AppTheme.headingStyle.copyWith(fontSize: 18),
            ),
          ),

          // Increment
          _buildButton(
            icon: Icons.add,
            onTap: onIncrement,
            isEnabled: true,
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isEnabled,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(size / 2),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: 18,
            color: isEnabled ? AppTheme.primaryColor : Colors.grey,
          ),
        ),
      ),
    );
  }
}
