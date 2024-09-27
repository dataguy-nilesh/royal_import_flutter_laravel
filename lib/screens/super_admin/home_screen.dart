import 'package:app/constants/image.dart';
import 'package:app/theme/theme_colors.dart';
import 'package:app/widgets/title_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import 'change_app_config_screen.dart';

class MyAppData {
  final bool access;
  final String appVersion;
  final String id;
  final String clientMessage;
  final String endDate;
  final String myMessage;
  final String email;
  final String contactNO;
  final String startDate;

  MyAppData({
    required this.id,
    required this.access,
    required this.appVersion,
    required this.clientMessage,
    required this.endDate,
    required this.myMessage,
    required this.email,
    required this.contactNO,
    required this.startDate,
  });

  factory MyAppData.fromSnapshot(DocumentSnapshot snapshot) {
    Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
    return MyAppData(
      id: data['id'],
      access: data['access'],
      appVersion: data['app_version'],
      clientMessage: data['client_message'],
      endDate: data['end_date'],
      myMessage: data['my_message'],
      email: data['email'],
      contactNO: data['contact_no'],
      startDate: data['start_date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'access': access,
      'app_version': appVersion,
      'client_message': clientMessage,
      'end_date': endDate,
      'my_message': myMessage,
      'email': email,
      'contact_no': contactNO,
      'start_date': startDate,
    };
  }
}

class AppConfigScreen extends StatefulWidget {
  const AppConfigScreen({super.key});

  @override
  State<AppConfigScreen> createState() => _AppConfigScreenState();
}

class _AppConfigScreenState extends State<AppConfigScreen> {
  @override
  Widget build(BuildContext context) {
    final appConfigCollection =
        FirebaseFirestore.instance.collection('app_config').doc('app_info');
    return Scaffold(
      appBar: AppBar(
        backgroundColor: white,
        iconTheme: const IconThemeData(color: kPrimaryColor),
        elevation: 3,
        leadingWidth: 85,
        centerTitle: true,
        leading: Row(
          children: [
            const Gap(10),
            Expanded(child: Image.asset(imageLogo)),
          ],
        ),
        title: const Text('App Config', style: TextStyle(color: kPrimaryColor)),
        actions: [
          IconButton(
              onPressed: () async {
                final doc = await appConfigCollection.get();

                if (mounted) {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => ChangeAppInfoScreen(
                      myAppData: MyAppData.fromSnapshot(doc),
                    ),
                  ));
                }
              },
              icon: const Icon(Icons.edit))
        ],
      ),
      body: Column(
        children: [
          const Gap(10),
          const CustomeText(
            text: "Current Records",
            fontSize: 22,
          ),
          StreamBuilder<DocumentSnapshot>(
            stream: appConfigCollection.snapshots(),
            builder: (BuildContext context,
                AsyncSnapshot<DocumentSnapshot> snapshot) {
              if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CircularProgressIndicator();
              }

              final data = MyAppData.fromSnapshot(snapshot.data!);

              return Card(
                child: ExpansionTile(
                  title: Text('App Version: ${data.appVersion}'),
                  subtitle: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          'Start Date:\n${DateFormat('MMM dd, yyy').format(DateTime.parse(data.startDate))}'),
                      Text(
                          'End Date:\n${DateFormat('MMM dd, yyy').format(DateTime.parse(data.endDate))}'),
                      Text(
                        'Access:\n${data.access ? "YES" : "NO"}',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  childrenPadding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  children: [FullCard(data: data)],
                ),
              );
            },
          ),
          const Gap(30),
          const CustomeText(text: "Old Records"),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: appConfigCollection.collection('archive').snapshots(),
              builder: (BuildContext context,
                  AsyncSnapshot<QuerySnapshot> snapshot) {
                if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }

                if (snapshot.hasData && snapshot.data!.docs.isEmpty) {
                  return Column(
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              CustomeText(text: 'No data found.', fontSize: 20),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }

                final docs = snapshot.data!.docs.reversed.toList();

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (BuildContext context, int index) {
                    MyAppData myAppData = MyAppData.fromSnapshot(docs[index]);

                    return Card(
                      child: ExpansionTile(
                        title: Text('App Version: ${myAppData.appVersion}'),
                        subtitle: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                                'Start Date:\n${DateFormat('MMM dd, yyy').format(DateTime.parse(myAppData.startDate))}'),
                            Text(
                                'End Date:\n${DateFormat('MMM dd, yyy').format(DateTime.parse(myAppData.endDate))}'),
                            Text(
                              'Access:\n${myAppData.access ? "YES" : "NO"}',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        childrenPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 10),
                        children: [FullCard(data: myAppData)],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class FullCard extends StatelessWidget {
  const FullCard({
    super.key,
    required this.data,
  });

  final MyAppData data;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Subscription Starts On"),
                  Text(DateFormat('MMM dd, yyy')
                      .format(DateTime.parse(data.startDate))),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Subscription Ends On"),
                  Text(DateFormat('MMM dd, yyy')
                      .format(DateTime.parse(data.endDate))),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("App Version"),
                  Text(data.appVersion),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("App Access"),
                  Text(data.access ? "Yes" : "No"),
                ],
              ),
            ),
            ListTile(
              title: const Text(
                "Client Message",
              ),
              subtitle: Text(
                data.clientMessage,
              ),
              trailing: const Tooltip(
                message:
                    "this message will be shown to client\nwhen  their access is revoked",
                triggerMode: TooltipTriggerMode.tap,
                child: Icon(Icons.info),
              ),
            ),
            ListTile(
              title: const Text("Note:"),
              trailing: const Tooltip(
                message: "What i have said to client",
                triggerMode: TooltipTriggerMode.tap,
                child: Icon(Icons.info),
              ),
              subtitle: Text(data.myMessage),
            ),
          ],
        ),
      ),
    );
  }
}
