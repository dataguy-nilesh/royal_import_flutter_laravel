import 'dart:io';
import 'package:app/models/main_category_list.dart';
import 'package:app/models/order-list.dart';
import 'package:app/utils/extensions.dart';
import 'package:app/utils/pdf_export_utils.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<File?> generateInvoice(Invoice invoice,
    [PdfPageFormat pageFormat = PdfPageFormat.a4]) async {
  return createFileFromBytes(await invoice.buildPdf(pageFormat));
}

class Invoice {
  Invoice(
      {required this.products,
      required this.customerName,
      required this.customerAddress,
      required this.invoiceNumber,
      required this.tax,
      required this.paymentInfo,
      required this.baseColor,
      required this.accentColor,
      required this.acceptedBy,
      required this.mainCategoryList,
      required this.acceptedAt});

  final List<Orders> products;
  final String customerName;
  final String customerAddress;
  final String invoiceNumber;
  final double tax;
  final String paymentInfo;
  final PdfColor baseColor;
  final PdfColor accentColor;
  final String acceptedBy;
  final List<MainCategoryData> mainCategoryList;
  final dynamic acceptedAt;

  static const _darkColor = PdfColors.blueGrey800;
  static const _lightColor = PdfColors.white;

  PdfColor get _baseTextColor => baseColor.isLight ? _lightColor : _darkColor;

  PdfColor get _accentTextColor => baseColor.isLight ? _lightColor : _darkColor;

  Future<Uint8List> _loadImage(String assetPath) async {
    final ByteData bytes = await rootBundle.load(assetPath);
    return bytes.buffer.asUint8List();
  }

  Future<Uint8List> buildPdf(PdfPageFormat pageFormat) async {
    // Create a PDF document.
    final doc = pw.Document();
    // final netImage = await networkImage(
    //     "https://firebasestorage.googleapis.com/v0/b/royal-imports.appspot.com/o/app%2Flogo.png?alt=media&token=31b75f39-885d-4544-92bd-fc0fa113905f");
    const logoPath = 'assets/images/logo.png';
    final logoData = await _loadImage(logoPath);
    // Add page to the PDF
    doc.addPage(
      pw.MultiPage(
        pageTheme: _buildTheme(
          pageFormat,
          await PdfGoogleFonts.robotoRegular(),
          await PdfGoogleFonts.robotoBold(),
          await PdfGoogleFonts.robotoItalic(),
        ),
        header: (c) => _buildHeader(c, logoData),
        footer: _buildFooter,
        build: (context) => [
          _contentTable(context),
          pw.SizedBox(height: 20),
          // _contentFooter(context),
          // pw.SizedBox(height: 20),
        ],
      ),
    );

    // Return the PDF file content
    return doc.save();
  }

  pw.Widget _buildHeader(pw.Context context, imageData) {
    return pw.Column(
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'ROYAL IMPORTS',
                    style: pw.TextStyle(
                      color: _baseTextColor,
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    '(D.A Patel & D.A Patel) ABN 65562467120',
                    style: const pw.TextStyle(
                      fontSize: 8,
                    ),
                  ),
                  // pw.SizedBox(height: 5),
                  // pw.Text(
                  //   '7 Longitude Ave, \nNearabup W.A. 6031,\nMOB: 0430118911, \nPH: (08) 93039443, \nFAX:(08) 93039443.',
                  //   style: const pw.TextStyle(
                  //     fontSize: 10,
                  //   ),
                  // ),
                  pw.SizedBox(height: 10),
                  pw.Text(
                    "To",
                    style: const pw.TextStyle(
                      fontSize: 10,
                    ),
                  ),
                  pw.Text(
                    customerName,
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  pw.Text(
                    customerAddress.toNewLine(),
                    style: const pw.TextStyle(
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            pw.DefaultTextStyle(
              style: const pw.TextStyle(
                fontSize: 10,
                color: _darkColor,
              ),
              child: pw.Expanded(
                child: pw.Container(
                  alignment: pw.Alignment.topRight,
                  padding: const pw.EdgeInsets.only(bottom: 8, left: 30),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      // pw.Image(
                      //   pw.MemoryImage(imageData),
                      //   width: 125,
                      //   height: 60,
                      //   fit: pw.BoxFit.fill,
                      // ),
                      pw.SizedBox(height: 20),
                      pw.Table(
                        // border: pw.TableBorder.all(),
                        children: [
                          pw.TableRow(
                              decoration: pw.BoxDecoration(
                                border: pw.Border.all(),
                              ),
                              children: [
                                pw.Padding(
                                  padding: const pw.EdgeInsets.all(4),
                                  child: pw.Column(
                                    crossAxisAlignment:
                                        pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Text("Order No."),
                                      pw.SizedBox(height: 2),
                                      pw.Text("Order Date."),
                                      pw.SizedBox(height: 2),
                                      pw.Text("Create Time."),
                                      pw.SizedBox(height: 2),
                                      pw.Text("Accepted Time.")
                                    ],
                                  ),
                                ),
                                pw.Padding(
                                    padding: const pw.EdgeInsets.all(4),
                                    child: pw.Column(
                                        crossAxisAlignment:
                                            pw.CrossAxisAlignment.start,
                                        children: [
                                          pw.Text(invoiceNumber),
                                          pw.SizedBox(height: 2),
                                          pw.Text(_formatDate(DateTime.parse(
                                              products.first.createdAt
                                                  .toString()))),
                                          pw.SizedBox(height: 2),
                                          pw.Text(DateFormat.jm().format(
                                              DateTime.parse(products
                                                  .first.createdAt
                                                  .toString()))),
                                          pw.SizedBox(height: 2),
                                          pw.Text(acceptedAt == null
                                              ? '-'
                                              : DateFormat.jm().format(
                                                  DateTime.parse(products
                                                      .first.acceptedAt
                                                      .toString()))),
                                        ]))
                              ])
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 10),
        if (context.pageNumber > 1) pw.SizedBox(height: 20)
      ],
    );
  }

  pw.Widget _buildFooter(pw.Context context) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Text(
          'Page ${context.pageNumber}/${context.pagesCount}',
          style: const pw.TextStyle(
            fontSize: 10,
            color: PdfColors.white,
          ),
        ),
      ],
    );
  }

  pw.PageTheme _buildTheme(
      PdfPageFormat pageFormat, pw.Font base, pw.Font bold, pw.Font italic) {
    return pw.PageTheme(
      pageFormat: pageFormat,
      theme: pw.ThemeData.withFont(
        base: base,
        bold: bold,
        italic: italic,
      ),
      buildBackground: (context) => pw.FullPage(
        ignoreMargins: true,
        // child: pw.SvgImage(svg: _bgShape!),
      ),
    );
  }

  pw.Widget _contentFooter(pw.Context context) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 2,
          child: pw.DefaultTextStyle(
            style: const pw.TextStyle(
              fontSize: 8,
              color: _darkColor,
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  // 'Thank you for your business',
                  'PAYMENT TERMS 07 DAYS',
                  style: pw.TextStyle(
                    color: _darkColor,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Container(
                  margin: const pw.EdgeInsets.only(top: 10, bottom: 3),
                  child: pw.Text(
                    'Bank Deposit BSB066178 Ac 10248470',
                    style: pw.TextStyle(
                      color: baseColor,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 10),
                  child: pw.Text(
                    'Pls Quote Inv No. Prompt payment is appreciated',
                    style: pw.TextStyle(
                      color: baseColor,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Container(
                  // margin: const pw.EdgeInsets.only(bottom: 5),
                  child: pw.Text(
                    'Claims & Credits within 48 hrs only',
                    style: pw.TextStyle(
                      color: _darkColor,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                // pw.Text(
                //   paymentInfo,
                //   style: const pw.TextStyle(
                //     fontSize: 8,
                //     lineSpacing: 5,
                //     color: _darkColor,
                //   ),
                // ),
              ],
            ),
          ),
        ),
        pw.Expanded(
          flex: 1,
          child: pw.DefaultTextStyle(
            style: const pw.TextStyle(
              fontSize: 8,
              color: _darkColor,
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Ex-GST Total:'),
                    pw.Text("__________________"),
                  ],
                ),
                pw.SizedBox(height: 5),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('GST Total:'),
                    pw.Text('__________________'),
                  ],
                ),
                pw.SizedBox(height: 5),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Total With GST:'),
                    pw.Text("__________________"),
                  ],
                ),
                pw.SizedBox(height: 4),
                pw.Divider(color: PdfColors.black),
                // pw.SizedBox(height: 2),
                pw.DefaultTextStyle(
                  style: pw.TextStyle(
                    color: baseColor,
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Invoice Total:'),
                      pw.Text("______________"),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // pw.Widget _contentTable(pw.Context context) {
  //   const tableHeaders = ['Qty', 'Item Description', 'Price', 'Tax', 'Total'];

  //   final groceryList = <Orders>[];
  //   final dairyList = <Orders>[];
  //   final frozenList = <Orders>[];

  //   for (var element in (products)) {
  //     switch (element.withProducts?.category?.categoryType) {
  //       case "Grocery":
  //         groceryList.add(element);
  //         break;
  //       case "Dairy":
  //         dairyList.add(element);
  //         break;
  //       case "Frozen":
  //         frozenList.add(element);
  //         break;
  //     }
  //   }

  //   return pw.Table(
  //     columnWidths: {
  //       0: const pw.FixedColumnWidth(25),
  //       1: const pw.FlexColumnWidth(),
  //       2: const pw.FixedColumnWidth(30),
  //       3: const pw.FixedColumnWidth(30),
  //       4: const pw.FixedColumnWidth(30),
  //     },
  //     border: pw.TableBorder.all(
  //       color: PdfColors.grey400,
  //       style: pw.BorderStyle.dashed,
  //       width: 0.5,
  //     ),
  //     children: [
  //       pw.TableRow(
  //         decoration: pw.BoxDecoration(
  //           borderRadius: const pw.BorderRadius.all(pw.Radius.circular(2)),
  //           color: PdfColors.grey300,
  //           border: pw.Border.all(),
  //         ),
  //         children: [
  //           ...tableHeaders
  //               .map(
  //                 (e) => pw.Padding(
  //                   padding: const pw.EdgeInsets.all(2),
  //                   child: pw.Text(
  //                     e,
  //                     style: const pw.TextStyle(
  //                       color: PdfColors.black,
  //                       fontSize: 8,
  //                     ),
  //                   ),
  //                 ),
  //               )
  //               .toList(),
  //         ],
  //       ),
  //       if (groceryList.isNotEmpty)
  //         pw.TableRow(
  //           decoration: pw.BoxDecoration(
  //             border: pw.Border.all(color: PdfColors.black),
  //           ),
  //           children: [
  //             pw.Text(""),
  //             pw.Text(
  //               "Grocery",
  //               style: pw.TextStyle(
  //                 color: PdfColors.black,
  //                 fontSize: 10,
  //                 fontBold: pw.Font.timesBold(),
  //               ),
  //             ),
  //           ],
  //         ),
  //       ...groceryList
  //           .map((e) => pw.TableRow(
  //                 children: [
  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text('${e.qty}',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text(
  //                         '${e.withProducts?.withCategory?.brand} ${e.withProducts?.desc} ${e.withProducts?.category?.categoryName}',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text('',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text('',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text('',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                 ],
  //               ))
  //           .toList(),
  //       if (frozenList.isNotEmpty)
  //         pw.TableRow(
  //           decoration: pw.BoxDecoration(
  //             border: pw.Border.all(color: PdfColors.black, width: 1),
  //           ),
  //           children: [
  //             pw.Text(""),
  //             pw.Text(
  //               "Frozen",
  //               style: const pw.TextStyle(
  //                 color: PdfColors.black,
  //                 fontSize: 8,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ...frozenList
  //           .map((e) => pw.TableRow(
  //                 children: [
  //                   // ...List.generate(
  //                   //   5,
  //                   //   (index) => pw.Padding(
  //                   //     padding: const pw.EdgeInsets.all(2),
  //                   //     child: pw.Text(
  //                   //       '${e.withCategory?.brand} ${e.desc} ${e.category?.categoryName}',
  //                   //       style: const pw.TextStyle(
  //                   //         color: PdfColors.black,
  //                   //         fontSize: 8,
  //                   //       ),
  //                   //     ),
  //                   //   ),
  //                   // ).toList()

  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text('${e.qty}',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text(
  //                         '${e.withProducts?.withCategory?.brand} ${e.withProducts?.desc} ${e.withProducts?.category?.categoryName}',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text('',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text('',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text('',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                 ],
  //               ))
  //           .toList(),
  //       if (dairyList.isNotEmpty)
  //         pw.TableRow(
  //           decoration: pw.BoxDecoration(
  //             border: pw.Border.all(color: PdfColors.black),
  //           ),
  //           children: [
  //             pw.Text(""),
  //             pw.Text(
  //               "Dairy",
  //               style: const pw.TextStyle(
  //                 color: PdfColors.black,
  //                 fontSize: 8,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ...dairyList
  //           .map((e) => pw.TableRow(
  //                 children: [
  //                   // ...List.generate(
  //                   //     5,
  //                   //     (index) => pw.Padding(
  //                   //         padding: const pw.EdgeInsets.all(2),
  //                   //         child: pw.Text(
  //                   //           '${e.withCategory?.brand} ${e.desc} ${e.category?.categoryName}',
  //                   //           style: const pw.TextStyle(
  //                   //             color: PdfColors.black,
  //                   //             fontSize: 8,
  //                   //           ),
  //                   //         ))).toList()
  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text('${e.qty}',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text(
  //                         '${e.withProducts?.withCategory?.brand} ${e.withProducts?.desc} ${e.withProducts?.category?.categoryName}',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text('',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text('',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                   pw.Padding(
  //                     padding: const pw.EdgeInsets.all(2),
  //                     child: pw.Text('',
  //                         style: const pw.TextStyle(
  //                             color: PdfColors.black, fontSize: 8)),
  //                   ),
  //                 ],
  //               ))
  //           .toList(),
  //     ],
  //   );
  // }

  pw.Widget _contentTable(pw.Context context) {
    const tableHeaders = ['Qty', 'Item Description', 'Price', 'Tax', 'Total'];

    List<MainCategoryData> mainCategories = mainCategoryList
      ..sort((a, b) => a.position!.compareTo(b.position!));
    Map<String, List<Orders>> categoryWiseOrders = {};

    for (var category in mainCategories) {
      categoryWiseOrders[category.mainCategoryName!] = [];
    }

    // Categorize products based on the dynamic main category list
    for (var element in products) {
      String? categoryType =
          element.withProducts?.mainCategory?.mainCategoryName;
      if (categoryType != null &&
          categoryWiseOrders.containsKey(categoryType)) {
        categoryWiseOrders[categoryType]?.add(element);
      }
    }

    return pw.Table(
      columnWidths: {
        0: const pw.FixedColumnWidth(25),
        1: const pw.FlexColumnWidth(),
        2: const pw.FixedColumnWidth(30),
        3: const pw.FixedColumnWidth(30),
        4: const pw.FixedColumnWidth(30),
      },
      border: pw.TableBorder.all(
        color: PdfColors.grey400,
        style: pw.BorderStyle.dashed,
        width: 0.5,
      ),
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(2)),
            color: PdfColors.grey300,
            border: pw.Border.all(),
          ),
          children: tableHeaders
              .map(
                (e) => pw.Padding(
                  padding: const pw.EdgeInsets.all(2),
                  child: pw.Text(
                    e,
                    style: const pw.TextStyle(
                      color: PdfColors.black,
                      fontSize: 8,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        // Iterate through each category and render rows dynamically
        ...mainCategories.expand((category) {
          final productList =
              categoryWiseOrders[category.mainCategoryName] ?? [];
          if (productList.isEmpty) return [];

          return [
            pw.TableRow(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.black),
              ),
              children: [
                pw.Text(""),
                pw.Text(
                  category.mainCategoryName!,
                  style: pw.TextStyle(
                    color: PdfColors.black,
                    fontSize: 10,
                    fontBold: pw.Font.timesBold(),
                  ),
                ),
              ],
            ),
            ...productList.map((product) => pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(2),
                      child: pw.Text('${product.qty}',
                          style: const pw.TextStyle(
                              color: PdfColors.black, fontSize: 8)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(2),
                      child: pw.Text(
                          '${product.withProducts?.withCategory?.brand} ${product.withProducts?.desc} ${product.withProducts?.category?.categoryName}',
                          style: const pw.TextStyle(
                              color: PdfColors.black, fontSize: 8)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(2),
                      child: pw.Text('',
                          style: const pw.TextStyle(
                              color: PdfColors.black, fontSize: 8)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(2),
                      child: pw.Text('',
                          style: const pw.TextStyle(
                              color: PdfColors.black, fontSize: 8)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(2),
                      child: pw.Text('',
                          style: const pw.TextStyle(
                              color: PdfColors.black, fontSize: 8)),
                    ),
                  ],
                ))
          ];
        }).toList(),
      ],
    );
  }
}

String _formatCurrency(double amount) {
  return '\$${amount.toStringAsFixed(2)}';
}

String _formatDate(DateTime date) {
  final format = DateFormat.yMMMd('en_US');
  return format.format(date);
}
