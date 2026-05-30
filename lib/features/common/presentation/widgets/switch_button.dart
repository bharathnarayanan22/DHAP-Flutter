import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';

class SwitchButton extends StatelessWidget {
  final User userDetails;
  final VoidCallback onSwitch;

  const SwitchButton({
    super.key,
    required this.userDetails,
    required this.onSwitch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 125,
      height: 40,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.accent],
        ),
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: FloatingActionButton.extended(
        heroTag: 'switchRoleFab',
        backgroundColor: Colors.transparent,
        onPressed: onSwitch, // just call the callback
        icon: const Icon(Icons.swap_horiz, color: Colors.white),
        label: Text(
          userDetails.role == "Volunteer" ? "Donor" : "Volunteer",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
