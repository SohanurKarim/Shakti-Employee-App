import 'package:concentric_transition/page_view.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:shakti_user_app/core/constants/constants.dart';
import '../../../../core/util/prefs_helper.dart';
import '../../data/data_sources/onboarding_data_source.dart';
import '../widgets/onboarding_item.dart';
import '../widgets/screen_transition_wrapper.dart';


class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final box = GetStorage();
  final GlobalKey<ScreenTransitionWrapperState> _animationKey = GlobalKey();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ScreenTransitionWrapper(
        key: _animationKey,
        child: ConcentricPageView(
          radius: 40,
          colors: data.map((e) => e.backgroundColor).toList(),
          itemCount: data.length,
          nextButtonBuilder: (context) {
            return DecoratedBox(
              decoration: const BoxDecoration(shape: BoxShape.circle, color: kWhite),
              child: SizedBox.fromSize(
                size: Size.square(40 * 2),
                child:  Icon(
                  Icons.arrow_forward,
                  size: 40,
                  color: kPrimary,
                ),

              ),
            );
          },
          onFinish: () {
            _animationKey.currentState?.triggerExitAnimation(() {
              PrefsHelper.setFirstTime(false);
              GoRouter.of(context).go('/login');
            });
          },
          itemBuilder: (int index) {
            return ItemWidget(data: data[index]);
          },
        ),
      ),
    );
  }
}
