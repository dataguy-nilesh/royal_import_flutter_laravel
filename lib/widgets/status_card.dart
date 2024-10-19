import 'package:app/utils/extensions.dart';
import 'package:app/widgets/title_widget.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../theme/theme_colors.dart';

class StatusCard extends StatelessWidget {
  final String? status;
  final String? receiptNo;
  final String? date;
  final String? restName;
  final String? acceptedBy;
  final String? acceptedTime;
  final Function()? onTap;
  const StatusCard({
    super.key,
    this.status,
    this.date,
    this.receiptNo,
    this.acceptedBy,
    this.acceptedTime,
    this.onTap,
    this.restName,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        color: setBgColor(status ?? ''),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              margin: const EdgeInsets.all(6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: kPrimaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: CustomeText(
                // text: "MAY 25,\n2023",
                text: date ?? "",
                color: white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                textAlign: TextAlign.center,
              ),
            ),
            const Gap(5),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Gap(8),
                  if (restName != null) ...[
                    CustomeText(
                      text: restName!.toCapitalized(),
                      color: black,
                      textOverflow: TextOverflow.ellipsis,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    )
                  ],
                  // const Gap(8
                  CustomeText(
                    text: "Order No: #$receiptNo",
                    color: kPrimaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),

                  if (acceptedBy != null)
                    CustomeText(
                      text: "Accepted By : $acceptedBy",
                      color: darkGrey,
                      fontSize: 15,
                    ),

                  if (acceptedTime != null)
                    CustomeText(
                      text: "Accepted Time : $acceptedTime",
                      color: darkGrey,
                      fontSize: 15,
                    ),
                  const Gap(8),
                  setStatus(status ?? ""),
                  const Gap(8),
                ],
              ),
            ),
            const Gap(10),
          ],
        ),
      ),
    );
  }

  setBgColor([String status = "Pending"]) {
    Color color = darkGrey;

    switch (status) {
      case "Pending":
        return color = pending;

      case "Confirmed":
        return color = confirm;

      case "Canceled":
        return color = cancel;
    }
  }
}

setStatus([String status = "Pending"]) {
  Color color = darkGrey;
  String statu = "";

  switch (status) {
    case "Pending":
      statu = "Pending";
      color = Colors.orange.shade700;
      break;
    case "Confirmed":
      statu = "Confirmed";
      color = Colors.green.shade700;
      break;
    case "Canceled":
      statu = "Canceled";
      color = Colors.red.shade700;
      break;
  }

  return CustomeText(
    text: statu,
    color: color,
    fontSize: 14,
    fontWeight: FontWeight.w700,
  );
}
