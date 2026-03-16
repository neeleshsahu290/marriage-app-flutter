// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:swan_match/core/theme/app_colors.dart';
import 'package:swan_match/shared/widgets/my_text.dart';

class LocationService {
  static Future<Position> getUserLocation(BuildContext context) async {
    while (true) {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        await _showLocationPopup(
          context,
          title: "Enable Location",
          message: "Location services are required to continue.",
          onPressed: () async {
            await Geolocator.openLocationSettings();
          },
        );
        continue;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        await _showLocationPopup(
          context,
          title: "Location Permission Required",
          message:
              "We need your location to find matches near you. Please allow location access.",
          onPressed: () async {
            await Geolocator.requestPermission();
          },
        );
        continue;
      }

      if (permission == LocationPermission.deniedForever) {
        await _showLocationPopup(
          context,
          title: "Permission Required",
          message:
              "Location permission is permanently denied. Please enable it from settings.",
          onPressed: () async {
            await Geolocator.openAppSettings();
          },
        );
        continue;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    }
  }

  // ================= POPUP =================

  static Future<void> _showLocationPopup(
    BuildContext context, {
    required String title,
    required String message,
    required VoidCallback onPressed,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false, // 🚫 prevent closing
      builder: (_) {
        return Dialog(
          backgroundColor: AppColors.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on,
                  size: 60,
                  color: Colors.redAccent,
                ),

                const SizedBox(height: 16),

                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 10),

                MyText(
                  text: message,
                  textAlignment: TextAlign.center,
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.cardBackground.withOpacity(
                        0.8,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.pop(context);
                      onPressed();
                    },
                    child: MyText(text: "Enable Location"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
