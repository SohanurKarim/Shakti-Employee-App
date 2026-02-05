import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shakti_user_app/core/constants/constants.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../../../core/widgets/app_style.dart';
import '../../../../core/widgets/custom_dialog.dart';
import '../../../../core/widgets/reusable_text.dart';
import '../../../auth/presentration/bloc/auth_bloc.dart';

class HomeScreen extends StatefulWidget {
  final String ein;
  final String password;

  const HomeScreen({super.key, required this.ein, required this.password});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final WebViewController _controller;
  bool _isLoading = true; // show loader initially

  @override
  void initState() {
    super.initState();

    late final PlatformWebViewControllerCreationParams params;
    if (Platform.isIOS) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    final controller = WebViewController.fromPlatformCreationParams(params);

    if (controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(true);
      (controller.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(false);
    }

    _controller = controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            debugPrint("Loading: $url");
            setState(() => _isLoading = true);
          },
          onPageFinished: (url) async {
            debugPrint("Finished: $url");

            // Step 1: Inject login
            if (url.contains("/Home/Login")) {
              final js = """
                document.getElementById('emailaddress').value = '${widget.ein}';
                document.getElementById('password').value = '${widget.password}';
                document.querySelector('button[type=submit]').click();
              """;
              await _controller.runJavaScript(js);
            }

            // Step 2: When we are at ERP home (after login success)
            if (url.contains("sandboxerp.shakti.org.bd:8072/") &&
                !url.contains("/Home/Login")) {
              setState(() => _isLoading = false); // hide loader

              // Inject JavaScript to hide footer & top bar
              final hideUIJs = """
                setTimeout(function() {
                var footer = document.getElementsByClassName('footer')[0];
                if (footer) { footer.style.display='none'; }

                var navBar = document.getElementsByClassName('navbar-custom')[0];
                if (navBar) { navBar.style.display='none'; }
                
                var mainContent = document.getElementsByClassName('content-page')[0];
                if (mainContent) { 
                  mainContent.style.marginTop = '0px'; 
                  mainContent.style.paddingTop = '0px'; 
                }

                var wrapper = document.getElementById('wrapper');
                if (wrapper) { 
                  wrapper.style.marginTop = '0px'; 
                  wrapper.style.paddingTop = '0px'; 
                }
                
              }, 150);
              """;

              // 🔑 Run the JavaScript inside WebView
              await _controller.runJavaScript(hideUIJs);

              // Small delay to ensure navbar/footer are removed
              Future.delayed(const Duration(milliseconds: 100), () {
                if (mounted) {
                  setState(() => _isLoading = false);
                }
              });
            }
          },
          onWebResourceError: (error) {
            debugPrint("WebView error: ${error.description}");
          },
        ),
      )
      ..loadRequest(Uri.parse("https://sandboxerp.shakti.org.bd:8072/"));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        state.maybeWhen(
          loggedOut: () {
            // Navigate to login screen after logout
            GoRouter.of(context).go('/login');
          },
          orElse: () {},
        );
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, dynamic result) => _handlePop(),
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: kBackground,
            title: ReusableText(
              text: "SHAKTI",
              style: appStyle(18.sp, kPrimary, FontWeight.bold),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.red),
                onPressed: () {
                  _logoutDialog();
                },
              ),
            ],
          ),
          body: Stack(
            children: [
              // Only show WebView after UI cleaned
              Offstage(
                offstage: _isLoading,
                child: WebViewWidget(controller: _controller),
              ),
              if (_isLoading)
                Container(
                  color: kBackground,
                  child: const Center(
                    child: CircularProgressIndicator(color: kPrimary,),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Separate function with explicit return type
  Future<RoutePopDisposition> _handlePop() async {
    // If WebView can go back, go back inside WebView
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return RoutePopDisposition.doNotPop;
    }

    // If Flutter navigator can pop (GoRouter)
    if (GoRouter.of(context).canPop()) {
      GoRouter.of(context).pop();
      return RoutePopDisposition.pop;
    }

    // At root route: show exit confirmation dialog
    bool exitApp = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CustomDialog(
        title: "Exit",
        description: "Do you really want to exit the app?",
        logo: Icon(Icons.exit_to_app, color: Colors.red, size: 60,),
        // replace with your logo
        txtOnNegativeBtn: "Cancel",
        txtOnPositiveBtn: "Exit",
        onCancel: () {
          Navigator.of(context).pop(false); // return false
        },
        onOk: () {
          Navigator.of(context).pop(true); // return true
        },
      ),
    );

    // Exit or stay
    if (exitApp == true) {
      SystemNavigator.pop(); // close app
      return RoutePopDisposition.pop;
    } else {
      return RoutePopDisposition.doNotPop;
    }
  }

  void _logoutDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CustomDialog(
        title: "Logout",
        description: "Are you sure you want to logout?",
        logo: Icon(Icons.logout, color: Colors.red, size: 60,),
        txtOnNegativeBtn: "Cancel",
        txtOnPositiveBtn: "Yes",
        onCancel: () {
          Navigator.of(context).pop(false); // close dialog
        },
        onOk: () {
          Navigator.of(context).pop(true); // close dialog
          // Dispatch logout event to AuthBloc
          context.read<AuthBloc>().add(const AuthEvent.logoutRequested());
        },
      ),
    );
  }
}
