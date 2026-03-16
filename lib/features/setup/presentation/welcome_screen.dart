import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:swan_match/core/constants/asset_constants.dart';
import 'package:swan_match/core/theme/app_colors.dart';
import 'package:swan_match/core/utils/extensions.dart';
import 'package:swan_match/features/setup/cubit/startup_cubit.dart';
import 'package:swan_match/features/setup/model/welcome_intent_model.dart';
import 'package:swan_match/shared/widgets/buttons/primarybutton.dart';
import 'package:swan_match/shared/widgets/my_text.dart';

// class WelcomeScreen extends StatelessWidget {
//   const WelcomeScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Column(
//         children: [
//           Expanded(
//             child: Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   MyText(
//                     text: context.tr.welcomeTitle,
//                     fontSize: 22.sp,
//                     fontWeight: FontWeight.w600,
//                   ),
//                   SizedBox(height: 2.h),
//                   MyText(
//                     text: context.tr.welcomeSubtitle,
//                     color: AppColors.textSecondary,
//                   ),
//                   SizedBox(height: 4.h),
//                   ...List.generate(
//                     getWelcomeIntentList(context).length,
//                     (index) => valueItem(getWelcomeIntentList(context)[index]),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           PrimaryButton(
//             btnText: context.tr.continueText,
//             onPressed: () {
//               context.read<StartupCubit>().completeWelcome();
//             },
//           ),
//           SizedBox(height: 4.h),
//         ],
//       ),
//     );
//   }

//   Widget valueItem(WelcomeIntentModel item) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 8, horizontal: 24),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 60,
//             height: 60,
//             decoration: BoxDecoration(
//               color: AppColors.secondary,
//               borderRadius: BorderRadius.circular(30),
//             ),
//             child: SvgPicture.asset(
//               item.icon,
//               width: 24,
//               height: 24,
//               fit: BoxFit.scaleDown,
//             ),
//           ),
//           SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 MyText(text: item.title, fontWeight: FontWeight.w600),
//                 // SizedBox(height: 4),
//                 MyText(text: item.description, color: AppColors.textSecondary),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;
  Timer? _timer;

  final List<String> images = [
    AssetConstants.swan1,
    AssetConstants.swan2,
    AssetConstants.swan3,
    AssetConstants.swan4,
    AssetConstants.swan5,
    AssetConstants.swan6,
  ];

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_currentPage < images.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      _controller.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );

      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: images.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(images[index], fit: BoxFit.cover),

                  /// Only Bottom Soft Fade
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.45,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.white.withOpacity(0.9),
                            Colors.white,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          /// 💍 Bottom Content
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                /// Title
                MyText(
                  text: "Find Your Forever",
                  textAlignment: TextAlign.center,
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),

                const SizedBox(height: 8),

                MyText(
                  text: "Two Souls. One Journey.",
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),

                const SizedBox(height: 25),

                /// Minimal Dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    images.length,
                    (index) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == index ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _currentPage == index
                            ? Colors.black
                            : Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                /// Premium Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: PrimaryButton(
                    btnText: "Start Your Journey",
                    onPressed: () {
                      context.read<StartupCubit>().completeWelcome();
                    },
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
