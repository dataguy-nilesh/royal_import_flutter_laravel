import 'package:app/constants/image.dart';
import 'package:app/screens/super_admin/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/title_widget.dart';

class BlankScreen extends StatelessWidget {
  final MyAppData myAppData;

  const BlankScreen({super.key, required this.myAppData});

  @override
  Widget build(BuildContext context) {
    final date =
        DateFormat('MMM dd, yyy').format(DateTime.parse(myAppData.endDate));
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                imageLogo,
                width: 260,
              ),
              const Gap(10),
              CustomeText(
                text: "Subsciption Ended On $date",
                fontSize: 20,
              ),
              const Gap(10),
              CustomeText(
                text: myAppData.clientMessage.replaceAll("\\n", "\n"),
                textAlign: TextAlign.center,
              ),
              const Gap(20),
              Row(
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
            ],
          ),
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
