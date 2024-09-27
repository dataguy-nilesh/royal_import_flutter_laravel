import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../theme/theme_colors.dart';


void showLoadingDialog(
    {required BuildContext context, String message = "Loading"}) {
  Future.delayed(const Duration(seconds: 0), () {
    showDialog(
        context: context,
        barrierColor: Colors.black.withOpacity(0.40),
        barrierDismissible: false, // set to false if you want to force a rating
        builder: (context) {
          return Dialog(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(
                    color: kPrimaryColor,
                  ),
                  const Gap(10),
                  Text(message),
                ],
              ),
            ),
          );
        });
  });
}

void hideLoadingDialog({required BuildContext context}) {
  Navigator.pop(context, false);
}
