import 'package:flutter/material.dart';
import '../utils/colors.dart';

class MapControls extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onLayersToggle;

  const MapControls({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onLayersToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildControlButton(
          icon: Icons.add,
          onPressed: onZoomIn,
        ),
        const SizedBox(height: 10),
        _buildControlButton(
          icon: Icons.remove,
          onPressed: onZoomOut,
        ),
        const SizedBox(height: 10),
        _buildControlButton(
          icon: Icons.layers,
          onPressed: onLayersToggle,
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: IconButton(
          icon: Icon(icon, color: AppColors.primary),
          onPressed: onPressed,
        ),
      ),
    );
  }
}
