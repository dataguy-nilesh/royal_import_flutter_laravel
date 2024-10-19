import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:app/constants/strings.dart';
import 'package:app/models/partner-list.dart';
import 'package:app/models/restaurant-list.dart';
import 'package:app/models/user-list.dart';
import 'package:dio/dio.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';
import 'package:printing/printing.dart';

class Partner {
  String name;
  String date;
  ImageProvider image;
  Partner({
    required this.name,
    required this.date,
    required this.image,
  });
}

Future<File?> makeContractPdf(String contract, UserData owner,
    ResturantDetailsData restaurantData, List<PartnerData> partnerData) async {
  //
  final pdf = Document();
  //
  final list = <Partner>[];

  for (var partner in partnerData) {
    final netImage =
        await networkImage('${APIConst.signature}${partner.signature}');
    list.add(Partner(
        name: partner.partnerName ?? '',
        image: netImage,
        date: DateFormat("dd MMM,yyyy")
            .format(DateTime.parse(partner.updatedAt.toString()))));
  }

  pdf.addPage(
    MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (context) {
        return [
          Text(
            textAlign: TextAlign.center,
            "Royal Imports",
            style: const TextStyle(fontSize: 20),
          ),
          SizedBox(height: 10),
          Text(
            textAlign: TextAlign.center,
            "7 Longitude Ave, Nearabup W.A. 6031 \nPH: (08) 93039443 FAX:(08) 93039443 royal.imports@hotmail.com",
          ),
          SizedBox(height: 10),
          Container(
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: PdfColors.black, width: 1),
            ),
            child: Text(
              "APPLICATION FOR CUSTOMER REGISTRATION",
            ),
          ),
          SizedBox(height: 10),
          Text(
            "Credit terms are strictly net 7 days",
          ),
          SizedBox(height: 10),
          buildDetailRow("Tranding Name", restaurantData.tradingName ?? ''),
          buildDetailRow("Address of Business", restaurantData.address ?? ''),
          buildDetailRow("Business Phone No", owner.contactNo ?? ''),
          buildDetailRow("Name of Owner", owner.fullname ?? ''),
          buildDetailRow("Business Type", restaurantData.businessType ?? ''),
          buildDetailRow("Email", owner.email ?? ''),
          SizedBox(height: 10),
          Text(contract.replaceAll("\\n", "\n\n")),
        ];
      },
    ),
  );
  pdf.addPage(Page(
    build: (context) => Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SizedBox(height: 10),
        buildDetailRow("Name", owner.fullname ?? ''),
        buildDetailRow(
            "Date", DateFormat("dd MMM,yyyy").format(DateTime.now())),
        SizedBox(height: 10),
        Text("Other Partners"),
        SizedBox(height: 10),
        ...(list)
            .map(
              (e) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.name),
                  Text(e.date),
                  Row(
                    children: [
                      Image(e.image, width: 120, height: 100, fit: BoxFit.fill),
                    ],
                  ),
                ],
              ),
            )
            .toList(),
        SizedBox(height: 60)
      ],
    ),
  ));
  return createFileFromBytes((await pdf.save()));
}

Widget buildDetailRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
        ),
        Spacer(),
        Text(
          value,
        ),
      ],
    ),
  );
}

Future<File?> createFileFromBytes(Uint8List bytes) async {
  String dir = (await getTemporaryDirectory()).path;
  File file = File("$dir/${DateTime.now().millisecondsSinceEpoch}.pdf");

  return await file.writeAsBytes(bytes);
}

Future<String?> download(String url, String ext) async {
  log(url.toString());
  try {
    Directory? dirDownload = await getTemporaryDirectory();

    if (dirDownload.existsSync()) {
      String tempPath = dirDownload.path;
      var filePath = '$tempPath/${DateTime.now().microsecondsSinceEpoch}.$ext';
      await Dio().download(url, filePath);

      // Save the file to external storage for Android
      String? externalPath;
      try {
        if (Platform.isAndroid) {
          externalPath =
              "/storage/emulated/0/Download/${DateTime.now().microsecondsSinceEpoch}.$ext";
          await Dio().download(url, externalPath);
        }
      } catch (e) {
        Fluttertoast.showToast(msg: "Failed to Download");
      }

      return externalPath ?? filePath;
    }
    return null;
  } catch (e) {
    Fluttertoast.showToast(msg: "Some error ${e.toString()}");
    return null;
  }
}


// Future<String?> download(String url, String ext) async {
//   log(url.toString());
//   try {
//     Directory? dirDownload = await getTemporaryDirectory();

//     if (dirDownload.existsSync()) {
//       String tempPath = dirDownload.path;
//       var filePath = '$tempPath/${DateTime.now().microsecondsSinceEpoch}.$ext';
//       await Dio().download(url, filePath);
//       try {
//         if (Platform.isAndroid) {
//           await Dio().download(url,
//               "/storage/emulated/0/Download/${DateTime.now().microsecondsSinceEpoch}.$ext");
//         }
//       } catch (e) {
//         Fluttertoast.showToast(msg: "Failed to Download");
//       }

//       return filePath;
//     }
//     return null;
//   } catch (e) {
//     Fluttertoast.showToast(msg: "Some error ${e.toString()}");
//     return null;
//   }
// }
