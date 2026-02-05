import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/constants.dart';
import '../../../../core/widgets/app_style.dart';

class PasswordTextField extends StatefulWidget {
  const PasswordTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.onEditingComplete,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final VoidCallback? onEditingComplete;

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
        constraints: const BoxConstraints(
        minWidth: double.infinity,
    ),
    child:TextFormField(
      cursorColor: kWhite,
      textInputAction: TextInputAction.next,
      keyboardType: TextInputType.text, // Fixed: Use TextInputType.text for passwords
      controller: widget.controller,
      focusNode: widget.focusNode, // Add this
      onEditingComplete: widget.onEditingComplete,
      obscureText: !_isPasswordVisible, // Fixed: Proper password visibility logic
      validator: (value) {
        if (value == null || value.isEmpty) { // Fixed: Proper null check
          return "Please enter valid password";
        }
        return null;
      },
      style: appStyle(12, kWhite, FontWeight.w600),
      decoration: InputDecoration(
        hintText: "Password",
        prefixIcon: const Icon(
          CupertinoIcons.lock_circle,
          size: 26,
          color: kGrayLight,
        ),
        suffixIcon: GestureDetector(
          onTap: () {
            setState(() {
              _isPasswordVisible = !_isPasswordVisible; // Fixed: Proper state toggle
            });
          },
          child: Icon(
            _isPasswordVisible
                ? Icons.visibility
                : Icons.visibility_off, // Fixed: Correct icon logic
            size: 26,
            color: kGrayLight,
          ),
        ),
        isDense: true,
        contentPadding: EdgeInsets.all(6.h),
        hintStyle: appStyle(12, kGray, FontWeight.w600),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: kRed, width: 0.5),
          borderRadius: BorderRadius.all(Radius.circular(12.r)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: kWhite, width: 0.5),
          borderRadius: BorderRadius.all(Radius.circular(12.r)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: kRed, width: 0.5),
          borderRadius: BorderRadius.all(Radius.circular(12.r)),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: kGray, width: 0.5),
          borderRadius: BorderRadius.all(Radius.circular(12.r)),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: kWhite, width: 0.5),
          borderRadius: BorderRadius.all(Radius.circular(12.r)),
        ),
        border: OutlineInputBorder(
          borderSide: const BorderSide(color: kWhite, width: 0.5),
          borderRadius: BorderRadius.all(Radius.circular(12.r)),
        ),
      ),
    ),
    );
  }
}