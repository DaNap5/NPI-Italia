import 'package:flutter/material.dart';

class FloatingDayPicker extends StatelessWidget {
  final String selectedDay;
  final ValueChanged<String> onDaySelected;

  const FloatingDayPicker({
    super.key,
    required this.selectedDay,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 20,
      right: 16,
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(24),
        shadowColor: Colors.black.withValues(alpha: 0.15),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.blue.shade100, width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: ['L', 'M', 'X', 'J', 'V'].map((day) {
              final isSelected = selectedDay == day;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: GestureDetector(
                  onTap: () => onDaySelected(day),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? Colors.blue.shade600
                          : Colors.grey.shade200,
                    ),
                    child: Center(
                      child: Text(
                        day,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
