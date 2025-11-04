import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/navigation_provider.dart';
import '../services/navigation_service.dart';
import '../utils/colors.dart';

class NavigationPanel extends StatelessWidget {
  const NavigationPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NavigationProvider>(
      builder: (context, navProvider, child) {
        if (!navProvider.isNavigating) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                // ignore: deprecated_member_use
                color: Colors.black.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Main instruction
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _getIconForInstruction(
                                navProvider.currentInstruction),
                            color: AppColors.primary,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                navProvider.currentInstruction,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              if (navProvider.instructions.isNotEmpty &&
                                  navProvider.currentStepIndex <
                                      navProvider.instructions.length)
                                Text(
                                  'in ${NavigationService.formatDistance(navProvider.instructions[navProvider.currentStepIndex]['distance'])}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Stats bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat(
                      Icons.straighten,
                      NavigationService.formatDistance(
                          navProvider.remainingDistance),
                      'Distance',
                    ),
                    Container(width: 1, height: 30, color: Colors.white30),
                    _buildStat(
                      Icons.access_time,
                      NavigationService.formatDuration(
                          navProvider.totalDuration *
                              (navProvider.remainingDistance /
                                  navProvider.totalDistance)),
                      'Time',
                    ),
                    Container(width: 1, height: 30, color: Colors.white30),
                    _buildStat(
                      Icons.navigation,
                      '${navProvider.currentStepIndex + 1}/${navProvider.instructions.length}',
                      'Steps',
                    ),
                  ],
                ),
              ),

              // Stop navigation button
              Padding(
                padding: const EdgeInsets.all(10),
                child: ElevatedButton.icon(
                  onPressed: () {
                    _showStopNavigationDialog(context, navProvider);
                  },
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop Navigation'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  IconData _getIconForInstruction(String instruction) {
    final lower = instruction.toLowerCase();

    if (lower.contains('right')) return Icons.turn_right;
    if (lower.contains('left')) return Icons.turn_left;
    if (lower.contains('straight') || lower.contains('continue'))
      // ignore: curly_braces_in_flow_control_structures
      return Icons.straight;
    if (lower.contains('u-turn')) return Icons.u_turn_right;
    if (lower.contains('arrive')) return Icons.location_on;

    return Icons.navigation;
  }

  void _showStopNavigationDialog(
      BuildContext context, NavigationProvider navProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stop Navigation'),
        content: const Text('Are you sure you want to stop navigation?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              navProvider.stopNavigation();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
  }
}
