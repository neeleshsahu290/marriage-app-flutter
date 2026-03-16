import 'package:flutter/material.dart';
import 'package:swan_match/core/theme/app_colors.dart';

class NoChatsEmptyWidget extends StatelessWidget {
  const NoChatsEmptyWidget({super.key});

  static const Color primaryColor = AppColors.primary;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                // ignore: deprecated_member_use
                color: primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline,
                size: 60,
                color: primaryColor,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "No Chats Found",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            const Text(
              "Start a conversation by accepting a match",
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
