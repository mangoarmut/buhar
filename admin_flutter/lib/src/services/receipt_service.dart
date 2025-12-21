
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/models.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart' show rootBundle;

class ReceiptService {
  final _currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');
  final _dateFormat = DateFormat('dd.MM.yyyy HH:mm');

  /// Prints a single receipt for an order
  Future<void> printOrderReceipt(Order order) async {
    final doc = pw.Document();
    
    // Load font if necessary, but standard Sans variants usually work for Turkish in printing/pdf
    // For specific chars, we might need a custom font. Using built-in for now.
    final font = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80, // 80mm thermal paper width
        margin: const pw.EdgeInsets.all(10),
        build: (pw.Context context) {
          return _buildReceiptLayout(context, order, font, fontBold);
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Receipt_${order.orderNumber}',
    );
  }

  /// Bulk prints multiple orders (concatenated or separate jobs)
  /// For simplified web flow, generating one long PDF is often better
  Future<void> printBulkReceipts(List<Order> orders) async {
    final doc = pw.Document();
    final font = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    for (var order in orders) {
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.roll80, 
          margin: const pw.EdgeInsets.all(10),
          build: (context) => _buildReceiptLayout(context, order, font, fontBold),
        ),
      );
    }

    await Printing.layoutPdf(
      onLayout: (format) => doc.save(),
      name: 'Bulk_Receipts_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  pw.Widget _buildReceiptLayout(pw.Context context, Order order, pw.Font font, pw.Font fontBold) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // HEADER
        pw.Center(
          child: pw.Column(
            children: [
              pw.Text('HLW LIKIT', style: pw.TextStyle(font: fontBold, fontSize: 20)),
              pw.Text('Elektronik Sigara Likitleri', style: pw.TextStyle(font: font, fontSize: 10)),
              pw.SizedBox(height: 5),
              pw.Text('SIPARIS FISI', style: pw.TextStyle(font: fontBold, fontSize: 14)),
              pw.Divider(thickness: 1, borderStyle: pw.BorderStyle.dashed),
            ],
          ),
        ),
        
        // METADATA
        pw.SizedBox(height: 10),
        _buildMetaRow('Tarih:', _dateFormat.format(order.createdAt ?? DateTime.now()), font, fontBold),
        _buildMetaRow('Siparis No:', '#${order.orderNumber}', font, fontBold),
        _buildMetaRow('Musteri:', order.customerName, font, fontBold),
        pw.SizedBox(height: 5),
        pw.Text('Adres: ${order.shippingAddress}', style: pw.TextStyle(font: font, fontSize: 10)),
        pw.SizedBox(height: 10),
        pw.Divider(thickness: 1, borderStyle: pw.BorderStyle.dashed),

        // ITEMS
        pw.SizedBox(height: 5),
        pw.ListView.builder(
          itemCount: order.items?.length ?? 0,
          itemBuilder: (context, index) {
            final item = order.items![index];
            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 8),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      // Product Name (Bold)
                      pw.Expanded(
                        child: pw.Text(
                          item.productName, 
                          style: pw.TextStyle(font: fontBold, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                  // Variant (Highlighted / Distinct)
                  if (item.variantName != null && item.variantName!.isNotEmpty)
                    pw.Container(
                      margin: const pw.EdgeInsets.only(left: 0, top: 2),
                      padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                      child: pw.Text(
                        '[ ${item.variantName} ]',
                        style: pw.TextStyle(font: font, fontSize: 9, fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  
                  // Qty & Price Line
                  pw.SizedBox(height: 2),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('${item.quantity} x ${_currencyFormat.format(item.unitPrice)}', style: pw.TextStyle(font: font, fontSize: 10)),
                      pw.Text(_currencyFormat.format(item.totalPrice), style: pw.TextStyle(font: fontBold, fontSize: 10)),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        pw.Divider(thickness: 1, borderStyle: pw.BorderStyle.dashed),

        // TOTALS
        _buildMetaRow('Ara Toplam:', _currencyFormat.format(order.subtotal), font, fontBold),
        if (order.discountAmount > 0)
          _buildMetaRow('Indirim:', '-${_currencyFormat.format(order.discountAmount)}', font, fontBold, color: PdfColors.black),
        _buildMetaRow('Kargo:', _currencyFormat.format(order.shippingCost), font, fontBold),
        pw.SizedBox(height: 5),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('GENEL TOPLAM:', style: pw.TextStyle(font: fontBold, fontSize: 14)),
            pw.Text(_currencyFormat.format(order.total), style: pw.TextStyle(font: fontBold, fontSize: 14)),
          ],
        ),
        pw.SizedBox(height: 20),
        
        // FOOTER
        pw.Center(child: pw.Text('Tesekkurler!', style: pw.TextStyle(font: font, fontSize: 12))),
        pw.Center(child: pw.Text('hlwlikit.com', style: pw.TextStyle(font: font, fontSize: 10))),
      ],
    );
  }

  pw.Widget _buildMetaRow(String label, String value, pw.Font font, pw.Font fontBold, {PdfColor? color}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: pw.TextStyle(font: font, fontSize: 10)),
        pw.Text(value, style: pw.TextStyle(font: fontBold, fontSize: 10, color: color)),
      ],
    );
  }
}
