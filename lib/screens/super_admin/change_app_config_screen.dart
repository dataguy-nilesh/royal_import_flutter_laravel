import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'home_screen.dart';

class ChangeAppInfoScreen extends StatefulWidget {
  final MyAppData myAppData;

  const ChangeAppInfoScreen({super.key, required this.myAppData});

  @override
  State createState() => _ChangeAppInfoScreenState();
}

class _ChangeAppInfoScreenState extends State<ChangeAppInfoScreen> {
  final CollectionReference appConfigCollection =
      FirebaseFirestore.instance.collection('app_config');

  final TextEditingController appVersionController = TextEditingController();
  final TextEditingController clientMessageController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController myMessageController = TextEditingController();
  final TextEditingController contactController = TextEditingController();

  bool accessValue = false;
  String? startDate;
  String? endDate;

  @override
  void initState() {
    accessValue = widget.myAppData.access;
    appVersionController.text = widget.myAppData.appVersion;
    clientMessageController.text = widget.myAppData.clientMessage;
    emailController.text = widget.myAppData.email;
    contactController.text = widget.myAppData.contactNO;
    endDate = widget.myAppData.endDate;
    myMessageController.text = widget.myAppData.myMessage;
    startDate = widget.myAppData.startDate;

    super.initState();
  }

  Future<void> addMyAppData() async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    MyAppData myAppData = MyAppData(
      id: id,
      access: accessValue,
      appVersion: appVersionController.text,
      clientMessage: clientMessageController.text,
      email: emailController.text,
      contactNO: contactController.text,
      endDate: endDate ?? "",
      myMessage: myMessageController.text,
      startDate: startDate ?? "",
    );

    // Add MyAppData to the "archive" subcollection
    await appConfigCollection
        .doc('app_info')
        .collection('archive')
        .doc(id)
        .set(myAppData.toJson());

    // Update the "app_info" document with MyAppData fields
    await appConfigCollection.doc('app_info').update(myAppData.toJson());

    // Clear the text fields
    appVersionController.clear();
    clientMessageController.clear();
    emailController.clear();
    myMessageController.clear();
    contactController.clear();

    // Reset the access radio button to false
    setState(() {
      accessValue = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('App Info'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'email'),
            ),
            const Gap(10),
            TextField(
              controller: contactController,
              decoration: const InputDecoration(labelText: 'Contact No'),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: appVersionController,
              decoration: const InputDecoration(labelText: 'App Version'),
            ),
            const Gap(10),
            TextField(
              controller: myMessageController,
              decoration: const InputDecoration(labelText: 'Note to Self'),
            ),
            const Gap(10),
            TextField(
              controller: clientMessageController,
              minLines: 5,
              maxLines: 7,
              decoration: const InputDecoration(labelText: 'Client Message'),
            ),
            const Gap(10),
            Row(
              children: [
                const Text('App Access:'),
                const SizedBox(width: 10),
                Radio(
                  value: true,
                  groupValue: accessValue,
                  onChanged: (value) {
                    setState(() {
                      accessValue = value as bool;
                    });
                  },
                ),
                const Text('Yes'),
                const SizedBox(width: 10),
                Radio(
                  value: false,
                  groupValue: accessValue,
                  onChanged: (value) {
                    setState(() {
                      accessValue = value as bool;
                    });
                  },
                ),
                const Text('No'),
              ],
            ),
            ListTile(
              title: Text(
                  'Start Date: ${(startDate?.toString() ?? " T ").split("T").first}'),
              trailing: IconButton(
                onPressed: () async {
                  DateTime? selectedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (selectedDate != null) {
                    setState(() {
                      startDate = selectedDate.toIso8601String();
                    });
                  }
                },
                icon: const Icon(Icons.date_range),
              ),
            ),
            ListTile(
              title: Text(
                  'End Date:   ${(endDate?.toString() ?? " T ").split("T").first}'),
              trailing: IconButton(
                onPressed: () async {
                  DateTime? selectedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (selectedDate != null) {
                    setState(() {
                      endDate = selectedDate.toIso8601String();
                    });
                  }
                },
                icon: const Icon(Icons.date_range),
              ),
            ),
            const Gap(10),
            ElevatedButton(
              onPressed: addMyAppData,
              child: const Text('Add New'),
            ),
          ],
        ),
      ),
    );
  }
}
