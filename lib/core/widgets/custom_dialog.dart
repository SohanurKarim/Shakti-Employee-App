import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/constants.dart';
import 'app_style.dart';
import 'custom_button.dart';

class CustomDialog extends StatelessWidget {
  final String title;
  final String description;
  final String? txtOnNegativeBtn;
  final String? txtOnPositiveBtn;
  final dynamic logo;
  final VoidCallback onCancel;
  final VoidCallback onOk;
  final bool? isOnNegativeBtnVisible;

  const CustomDialog({
    super.key,
    required this.title,
    required this.description,
    required this.logo,
    required this.onCancel,
    required this.onOk,
    this.txtOnNegativeBtn,
    this.txtOnPositiveBtn,
    this.isOnNegativeBtnVisible,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: _dialogContent(context),
    );
  }

  _dialogContent(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _logoSection(),
          SizedBox(height: 15.h),
          _titleSection(),
          SizedBox(height: 10.h),
          _descriptionSection(),
          SizedBox(height: 20.h),
          _buttonSection(context),
        ],
      ),
    );
  }

  _logoSection() {
    if(logo is String){
      return Image.asset(
        logo, // Pass URL or local asset path of logo
        width: 60,
        height: 60,
      );
    }else if(logo is Widget){
      return SizedBox(
        width: 60,
        height: 60,
        child: Center(child: logo,),
      );
    }
    return const SizedBox.shrink();
  }

  _titleSection() {
    return Text(title, style: appStyle(14, kDark, FontWeight.w600));
  }

  _descriptionSection() {
    return Text(description,
        textAlign: TextAlign.center,
        style: appStyle(13, kDark, FontWeight.w400));
  }

  _buttonSection(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        if (isOnNegativeBtnVisible != false) // 👈 only render when true or null
          CustomButton(
            onTap: onCancel,
            text: txtOnNegativeBtn ?? 'Cancel',
            btnWidth: 60.w,
            btnColor: kRed,
            btnHeight: 30.w,
          ),
        CustomButton(
          onTap: onOk,
          text: txtOnPositiveBtn ?? 'OK',
          btnWidth: 60.w,
          btnColor: kPrimary,
          btnHeight: 30.w,
        ),
      ],
    );
  }
}
