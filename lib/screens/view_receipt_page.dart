import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:pdf/pdf.dart' as p;
import 'package:pdfx/pdfx.dart';
import 'package:printing/printing.dart';

class ViewReceiptPage extends StatefulWidget {
  final String url;
  const ViewReceiptPage({super.key, required this.url});

  @override
  State<ViewReceiptPage> createState() => _ViewReceiptPageState();
}

class _ViewReceiptPageState extends State<ViewReceiptPage> {
  late PdfController pdfController;

  @override
  void initState() {
    pdfController = PdfController(
      document: PdfDocument.openFile(widget.url),
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Order Receipt"),
      ),
      body: Column(
        children: [
          Expanded(
            child: PdfView(
              controller: pdfController,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: () async {
                final file = File(widget.url);
                Uint8List bytes = file.readAsBytesSync();
                await Printing.layoutPdf(
                    onLayout: (p.PdfPageFormat format) async => bytes);
              },
              child: const Text("Print"),
            ),
          ),
          const Gap(10),
        ],
      ),
    );
  }
}
