import 'package:flutter/material.dart';

class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.minValue = 1,
    this.maxValue = 100,
    this.step = 1,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final int minValue;
  final int maxValue;
  final int step;

  void _showSliderDialog(BuildContext context) {
    int? dialogValue = value;
    showDialog(
      context: context,
      builder: (context) {
        // Use StatefulBuilder to manage the state of the slider within the dialog.
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Set $label'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${dialogValue ?? value}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Slider(
                    value: (dialogValue ?? value).toDouble(),
                    min: minValue.toDouble(),
                    max: maxValue.toDouble(),
                    divisions: (maxValue - minValue) ~/ step > 0
                        ? (maxValue - minValue) ~/ step
                        : null,
                    label: (dialogValue ?? value).round().toString(),
                    onChanged: (newValue) {
                      // Snap to the nearest step value
                      final snappedValue = (newValue / step).round() * step;
                      setState(
                        () => dialogValue = snappedValue.clamp(
                          minValue,
                          maxValue,
                        ),
                      );
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  child: const Text('Cancel'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                TextButton(
                  child: const Text('Set'),
                  onPressed: () {
                    if (dialogValue != null) onChanged(dialogValue!);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, size: 28),
                onPressed: value > minValue
                    ? () => onChanged((value - step).clamp(minValue, maxValue))
                    : null,
                color: theme.colorScheme.primary,
                disabledColor: Colors.grey.shade300,
              ),
              GestureDetector(
                onTap: () => _showSliderDialog(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    '$value',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, size: 28),
                onPressed: value < maxValue
                    ? () => onChanged((value + step).clamp(minValue, maxValue))
                    : null,
                color: theme.colorScheme.primary,
                disabledColor: Colors.grey.shade300,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
