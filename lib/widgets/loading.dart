import 'package:flutter/material.dart';

import '../constants/image.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const SizedBox(
            height: 100,
            width: 100,
            child: CircularProgressIndicator(
              strokeWidth: 5,
            ),
          ),
          Center(
            child: Image.asset(
              imageAppIcon,
              height: 55,
            ),
          ),
        ],
      ),
    );
  }
}

showLoadingWidget(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => const LoadingWidget(),
  );
}

hideLoadingWidget(BuildContext context) {
  Navigator.pop(context);
}
