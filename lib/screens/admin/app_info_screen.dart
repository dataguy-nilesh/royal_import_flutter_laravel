import 'package:app/constants/image.dart';
import 'package:app/theme/theme_colors.dart';
import 'package:app/utils/extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';

import '../super_admin/home_screen.dart';

class AppInfoScreen extends StatelessWidget {
  final MyAppData myAppData;

  const AppInfoScreen({super.key, required this.myAppData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: white,
        foregroundColor: kPrimaryColor,
        iconTheme: const IconThemeData(color: kPrimaryColor),
        title: const Text(
          "App Info",
          style: TextStyle(color: kPrimaryColor),
        ),
        elevation: 1,
        centerTitle: true,
      ),
      backgroundColor: Colors.grey.shade50,
      body: Center(
        child: Column(
          children: [
            const Gap(10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(20),
              child: Image.asset(
                imageLogo,
                width: 250,
              ),
            ),
            const Gap(30),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  ListTile(
                    leading: const Text("Subscription Starts On"),
                    trailing: Text(
                        DateTime.parse(myAppData.startDate).formatDateDDMMYYY),
                  ),
                  ListTile(
                    leading: const Text("Subscription Ends On"),
                    trailing: Text(
                        DateTime.parse(myAppData.endDate).formatDateDDMMYYY),
                  ),
                  const ListTile(
                    leading: Text("App Version"),
                    trailing: Text("1.0.0"),
                  ),
                ],
              ),
            ),
            const Gap(20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _launchDialPad(myAppData.contactNO);
                      },
                      icon: const Icon(Icons.call),
                      label: const Text("Call"),
                    ),
                  ),
                  const Gap(10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _launchMail(myAppData.email);
                      },
                      icon: const Icon(Icons.email),
                      label: const Text("Email"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _launchDialPad(String phoneNumber) async {
    final url = 'tel:$phoneNumber';
    if (await canLaunchUrl(Uri.parse(url))) {
      if (await launchUrl(Uri.parse(url))) {
        //dialer opened
        print("Yoo");
      } else {
        print("Noo");

        //dailer is not opened
      }
    } else {
      throw 'Could not launch $url';
    }
  }

  void _launchMail(String email) async {
    final url = 'mailto:$email';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }
}
