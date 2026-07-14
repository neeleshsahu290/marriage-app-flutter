// ignore_for_file: use_build_context_synchronously

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:swan_match/core/router/route_names.dart';
import 'package:swan_match/core/services/location_service.dart';
import 'package:swan_match/core/theme/app_colors.dart';
import 'package:swan_match/core/utils/extensions.dart';
import 'package:swan_match/core/utils/utils.dart';
import 'package:swan_match/features/onboarding/cubit/onboarding_form_cubit.dart';
import 'package:swan_match/features/onboarding/model/error_model.dart';
import 'package:swan_match/features/onboarding/model/form_page_model.dart';
import 'package:swan_match/features/onboarding/presentation/screens/onboarding_page.dart';
import 'package:swan_match/features/onboarding/presentation/widget/navigate_btn.dart';
import 'package:swan_match/features/setup/cubit/startup_cubit.dart';
import 'package:swan_match/shared/widgets/loaders/app_loader.dart';

class OnboardingScreen extends StatefulWidget {
  final bool isEdit;

  const OnboardingScreen({super.key, required this.isEdit});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final ValueNotifier<int> _currentIndex = ValueNotifier<int>(0);
  double? latitude;
  double? longitude;

  List<FormPageModel> pages = [];

  loadPages() {
    final pageList = formFeilds.map((e) => FormPageModel.fromJson(e)).toList();

    if (widget.isEdit && pageList.isNotEmpty) {
      pageList.removeLast();
    }

    pages = pageList;
  }

  loadFildsData() {
    List<Map<String, ErrorModel>> errorListmap = [];

    for (var page in pages) {
      Map<String, ErrorModel> map = {};
      for (var feild in page.fields) {
        map[feild.keyName] = ErrorModel(
          errorTxt: feild.errorText,
          isVerified: !feild.isRequired,
        );
      }
      errorListmap.add(map);
    }

    context.read<OnboardingFormCubit>().insertFeildData(
      fieldsData,
      errorListmap,
      isEdit: widget.isEdit,
    );
  }

  bool isLoading = true;

  Future<void> getLocation() async {
    // If editing profile → ask user first
    if (widget.isEdit) {
      final shouldUpdate = await _showLocationUpdateDialog();

      if (shouldUpdate != true) {
        return;
      }
    }

    final position = await LocationService.getUserLocation(context);

    if (position != null && mounted) {
      latitude = position.latitude;
      longitude = position.longitude;
      log("User location: Lat: $latitude, Lng: $longitude");

      context.read<OnboardingFormCubit>().updateFields({
        "latitude": latitude,
        "longitude": longitude,
      });
    }
  }

  Future<bool?> _showLocationUpdateDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text("Update Location"),
          content: const Text("Do you want to update your current location?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text("No"),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text("Yes"),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await loadPages();
      await loadFildsData();
      if (widget.isEdit) {
        await context.read<OnboardingFormCubit>().setProfileData();
      }
      isLoading = false;
      setState(() {});

      await getLocation();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> submit(BuildContext context) async {
    showCustomProgressDialog(context, message: context.tr.submitting);

    final isValue = await context.read<OnboardingFormCubit>().submitForm();

    if (!context.mounted) return;

    dismissCustomProgressDialog(context);

    if (isValue) {
      context.read<StartupCubit>().setOnboardingDone();
      context.go(RouteNames.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: isLoading
            ? Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  SizedBox(height: 2.h),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: ValueListenableBuilder(
                        valueListenable: _currentIndex,
                        builder: (context, value, _) {
                          return LayoutBuilder(
                            builder: (context, constraints) {
                              final progress = (value + 1) / pages.length;

                              return Align(
                                alignment: Alignment.centerLeft,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                  width: constraints.maxWidth * progress,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(6),
                                      bottomLeft: Radius.circular(6),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),

                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),

                      itemCount: pages.length,
                      onPageChanged: (index) {
                        _currentIndex.value = index;
                      },
                      itemBuilder: (context, index) {
                        return RepaintBoundary(
                          child: OnboardingPage(
                            pageData: pages[index],
                            currentPage: index,
                            isEdit: widget.isEdit,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  ValueListenableBuilder(
                    valueListenable: _currentIndex,
                    builder: (context, value, child) {
                      return NavigateBtn(
                        currentPage: value,

                        onNextClick: () {
                          bool isValid = context
                              .read<OnboardingFormCubit>()
                              .isValidFeilds(value);
                          if (isValid) {
                            if (value < pages.length - 1) {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            } else {
                              submit(context);
                            }
                          } else {
                            Utils.showError(context.tr.errorFillAllFields);
                          }
                        },
                        onPreviousClick: () {
                          if (value > 0) {
                            _pageController.previousPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 30),
                ],
              ),
      ),
    );
  }
}
