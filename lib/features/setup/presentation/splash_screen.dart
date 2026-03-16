// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:swan_match/core/constants/asset_constants.dart';
import 'package:swan_match/core/router/route_names.dart';
import 'package:swan_match/core/theme/app_colors.dart';
import 'package:swan_match/core/utils/extensions.dart';
import 'package:swan_match/features/setup/cubit/startup_cubit.dart';
import 'package:swan_match/shared/widgets/my_text.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startSplash();
  }

  Future<void> _startSplash() async {
    // Optional: show logo animation
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    context.read<StartupCubit>().completeSplash();

    if (context.read<StartupCubit>().homeScreenMove()) {
      context.go(RouteNames.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,

          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.4),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: EdgeInsets.all(20),
              child: Image.asset(
                AssetConstants.logo,
                height: 20.h,
                width: 20.h,
              ),
            ),
            SizedBox(height: 2.h),

            MyText(
              text: context.tr.appName,
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
            SizedBox(height: 2.h),
            MyText(text: context.tr.splashTagline),
          ],
        ),
      ),
    );
  }
}

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   final PageController _controller = PageController();
//   int _currentPage = 0;
//   Timer? _timer;

//   final List<String> images = [
//     AssetConstants.swan1,
//     AssetConstants.swan2,
//     AssetConstants.swan3,
//     AssetConstants.swan4,
//     AssetConstants.swan5,
//     AssetConstants.swan6,
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _startAutoSlide();
//   }

//   void _startAutoSlide() {
//     _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
//       if (_currentPage < images.length - 1) {
//         _currentPage++;
//       } else {
//         _currentPage = 0;
//       }

//       _controller.animateToPage(
//         _currentPage,
//         duration: const Duration(milliseconds: 600),
//         curve: Curves.easeInOut,
//       );

//       setState(() {});
//     });
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           /// 🌌 Fullscreen Slider
//           PageView.builder(
//             controller: _controller,
//             itemCount: images.length,
//             onPageChanged: (index) {
//               setState(() {
//                 _currentPage = index;
//               });
//             },
//             itemBuilder: (context, index) {
//               return Stack(
//                 fit: StackFit.expand,
//                 children: [
//                   Image.asset(images[index], fit: BoxFit.cover),

//                   /// 🌑 Soft Gradient Overlay
//                   Container(
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.topCenter,
//                         end: Alignment.bottomCenter,
//                         colors: [
//                           Colors.black.withOpacity(0.35),
//                           const Color(0xFFFF1F57).withOpacity(0.25),
//                           Colors.black.withOpacity(0.75),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),

//           /// 💍 Bottom Content
//           SafeArea(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 /// Title
//                 MyText(
//                   text: "Find Your Forever",
//                   textAlignment: TextAlign.center,
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.textInverse,
//                 ),

//                 const SizedBox(height: 10),

//                 MyText(
//                   text: "Two Souls. One Journey.",
//                   color: AppColors.cardBackground,
//                 ),

//                 const SizedBox(height: 25),

//                 /// 🔵 Dots Indicator
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: List.generate(
//                     images.length,
//                     (index) => AnimatedContainer(
//                       duration: const Duration(milliseconds: 300),
//                       margin: const EdgeInsets.symmetric(horizontal: 4),
//                       width: _currentPage == index ? 20 : 8,
//                       height: 8,
//                       decoration: BoxDecoration(
//                         color: _currentPage == index
//                             ? AppColors.primary
//                             : AppColors.cardBackground,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 30),

//                 PrimaryButton(
//                   btnText: "Start Your Journey",
//                   onPressed: () {
//                     if (!mounted) return;

//                     context.read<StartupCubit>().completeSplash();

//                     if (context.read<StartupCubit>().homeScreenMove()) {
//                       context.go(RouteNames.home);
//                     }
//                   },
//                 ),
//                 SizedBox(height: 10.h),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   final PageController _controller = PageController();
//   int _currentPage = 0;
//   Timer? _timer;

//   final List<String> images = [
//     AssetConstants.swan1,
//     AssetConstants.swan2,
//     AssetConstants.swan3,
//     AssetConstants.swan4,
//     AssetConstants.swan5,
//     AssetConstants.swan6,
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _startAutoSlide();
//   }

//   void _startAutoSlide() {
//     _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
//       if (_currentPage < images.length - 1) {
//         _currentPage++;
//       } else {
//         _currentPage = 0;
//       }

//       _controller.animateToPage(
//         _currentPage,
//         duration: const Duration(milliseconds: 600),
//         curve: Curves.easeInOut,
//       );

//       setState(() {});
//     });
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Stack(
//         children: [
//           PageView.builder(
//             controller: _controller,
//             itemCount: images.length,
//             onPageChanged: (index) {
//               setState(() {
//                 _currentPage = index;
//               });
//             },
//             itemBuilder: (context, index) {
//               return Stack(
//                 fit: StackFit.expand,
//                 children: [
//                   Image.asset(images[index], fit: BoxFit.cover),

//                   /// Only Bottom Soft Fade
//                   Align(
//                     alignment: Alignment.bottomCenter,
//                     child: Container(
//                       height: MediaQuery.of(context).size.height * 0.45,
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           begin: Alignment.topCenter,
//                           end: Alignment.bottomCenter,
//                           colors: [
//                             Colors.transparent,
//                             Colors.white.withOpacity(0.9),
//                             Colors.white,
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),

//           /// 💍 Bottom Content
//           SafeArea(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 /// Title
//                 MyText(
//                   text: "Find Your Forever",
//                   textAlignment: TextAlign.center,
//                   fontSize: 32,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.black,
//                 ),

//                 const SizedBox(height: 8),

//                 MyText(
//                   text: "Two Souls. One Journey.",
//                   fontSize: 16,
//                   color: Colors.grey.shade600,
//                 ),

//                 const SizedBox(height: 25),

//                 /// Minimal Dots
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: List.generate(
//                     images.length,
//                     (index) => Container(
//                       margin: const EdgeInsets.symmetric(horizontal: 4),
//                       width: _currentPage == index ? 18 : 6,
//                       height: 6,
//                       decoration: BoxDecoration(
//                         color: _currentPage == index
//                             ? Colors.black
//                             : Colors.grey.shade400,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 30),

//                 /// Premium Button
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 30),
//                   child: PrimaryButton(
//                     btnText: "Start Your Journey",
//                     onPressed: () {
//                       if (!mounted) return;

//                       context.read<StartupCubit>().completeSplash();

//                       if (context.read<StartupCubit>().homeScreenMove()) {
//                         context.go(RouteNames.home);
//                       }
//                     },
//                   ),
//                 ),

//                 const SizedBox(height: 40),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
