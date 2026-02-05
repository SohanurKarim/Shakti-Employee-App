import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/constants.dart';
import '../../../../core/widgets/app_style.dart';

class EmailTextField extends StatelessWidget {
  const EmailTextField(
      {super.key,
      this.onEditingComplete,
      this.keyboardType,
      this.initialValue,
      this.controller,
      this.hintText,
      this.prefixIcon,
      required this.focusNode});

  final void Function()? onEditingComplete;
  final TextInputType? keyboardType;
  final String? initialValue;
  final TextEditingController? controller;
  final String? hintText;
  final Widget? prefixIcon;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: double.infinity,
      ),
      child: TextFormField(
        cursorColor: kWhite,
        textInputAction: TextInputAction.next,
        onEditingComplete: onEditingComplete,
        keyboardType: keyboardType ?? TextInputType.emailAddress,
        initialValue: initialValue,
        controller: controller,
        focusNode: focusNode,
        validator: (value) {
          if (value!.isEmpty) {
            return "Please enter valid data";
          } else {
            return null;
          }
        },
        style: appStyle(12, kWhite, FontWeight.w600),
        decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: prefixIcon,
            isDense: true,
            contentPadding: EdgeInsets.all(6.h),
            hintStyle: appStyle(12, kGray, FontWeight.w600),
            errorBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: kRed, width: .5),
                borderRadius: BorderRadius.all(Radius.circular(12.r))),
            focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: kWhite, width: .5),
                borderRadius: BorderRadius.all(Radius.circular(12.r))),
            focusedErrorBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: kRed, width: .5),
                borderRadius: BorderRadius.all(Radius.circular(12.r))),
            disabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: kGray, width: .5),
                borderRadius: BorderRadius.all(Radius.circular(12.r))),
            enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: kWhite, width: .5),
                borderRadius: BorderRadius.all(Radius.circular(12.r))),
            border: OutlineInputBorder(
                borderSide: const BorderSide(color: kWhite, width: .5),
                borderRadius: BorderRadius.all(Radius.circular(12.r)))),
      ),
    );
  }
}
