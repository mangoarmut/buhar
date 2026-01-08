import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:buhar_server_client/buhar_server_client.dart';
import 'dart:convert';

class InvoiceService {
  Future<void> printInvoice(ShopOrder order) async {
    final pdf = pw.Document();

    final fontRegular = await PdfGoogleFonts.interRegular();
    final fontBold = await PdfGoogleFonts.interBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(
          base: fontRegular,
          bold: fontBold,
        ),
        build: (pw.Context context) {
          return _buildInvoiceLayout(order);
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'fatura-${order.orderNumber}.pdf',
    );
  }

  Future<void> printBulkInvoices(List<ShopOrder> orders) async {
    final pdf = pw.Document();
    final fontRegular = await PdfGoogleFonts.interRegular();
    final fontBold = await PdfGoogleFonts.interBold();

    final theme = pw.ThemeData.withFont(
      base: fontRegular,
      bold: fontBold,
    );

    for (var order in orders) {
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          theme: theme,
          build: (pw.Context context) {
            return _buildInvoiceLayout(order);
          },
        ),
      );
    }

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Toplu_Faturalar_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  pw.Widget _buildInvoiceLayout(ShopOrder order) {
    Map<String, dynamic> shippingAddress = {};
    try {
      if (order.shippingAddress != null && order.shippingAddress.isNotEmpty) {
         shippingAddress = jsonDecode(order.shippingAddress);
      }
    } catch (_) {}

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Header
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('HLW Likit', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text('FATURA', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.Text('#${order.orderNumber}', style: const pw.TextStyle(fontSize: 16)),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 20),

        // Company & Customer Info
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('GÖNDEREN:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: PdfColors.grey700)),
                pw.Text('HLW Likit', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text('istanbul, Turkiye'),
                pw.Text('info@hlwlikit.com'),
                pw.Text('www.hlwlikit.com'),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text('ALICI:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: PdfColors.grey700)),
                pw.Text(order.customerName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text(shippingAddress['address_line'] ?? shippingAddress['address'] ?? ''),
                pw.Text('${shippingAddress['district'] ?? ''} / ${shippingAddress['city'] ?? ''} / ${shippingAddress['country'] ?? ''}'),
                pw.Text(order.customerPhone),
                pw.Text(order.customerEmail),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 20),

        // Date Info
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('Sipariş Tarihi: ${order.createdAt != null ? DateFormat('dd.MM.yyyy HH:mm').format(order.createdAt!) : "-"}'),
            pw.Text('Ödeme Yöntemi: ${order.paymentMethod == "cod" || order.paymentMethod == "door" ? "Kapıda Ödeme" : "Havale / EFT"}'),
          ],
        ),
        pw.Divider(),

        // Items Table
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300),
          children: [
            // Header Row
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey100),
              children: [
                _buildTableCell('Ürün', align: pw.TextAlign.left, isHeader: true),
                _buildTableCell('Adet', align: pw.TextAlign.center, isHeader: true),
                _buildTableCell('Birim Fiyat', align: pw.TextAlign.right, isHeader: true),
                _buildTableCell('Toplam', align: pw.TextAlign.right, isHeader: true),
              ],
            ),
            // Item Rows
            ...(order.items ?? []).map((item) => pw.TableRow(
              children: [
                _buildTableCell('${item.productName}${item.variantName != null ? "\n(${item.variantName})" : ""}'),
                _buildTableCell('${item.quantity}', align: pw.TextAlign.center),
                _buildTableCell('${item.unitPrice.toStringAsFixed(2)} TL', align: pw.TextAlign.right),
                _buildTableCell('${item.totalPrice.toStringAsFixed(2)} TL', align: pw.TextAlign.right),
              ],
            )).toList(),
          ],
        ),
        pw.SizedBox(height: 20),

        // Totals
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Container(
              width: 200,
              child: pw.Column(
                children: [
                  _buildSummaryRow('Ara Toplam:', order.subtotal),
                  if (order.shippingCost > 0) _buildSummaryRow('Kargo:', order.shippingCost),
                  if (order.doorFee > 0) _buildSummaryRow('Kapıda Ödeme Farkı:', order.doorFee),
                  if (order.discountAmount > 0) _buildSummaryRow('İndirim:', -order.discountAmount, color: PdfColors.red),
                  pw.Divider(),
                  _buildSummaryRow('GENEL TOPLAM:', order.total, isTotal: true),
                ],
              ),
            ),
          ],
        ),

        // Footer
        pw.Spacer(),
        pw.Divider(),
        pw.Center(child: pw.Text('Bizi tercih ettiğiniz için teşekkür ederiz!', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600))),
      ],
    );
  }

  pw.Widget _buildTableCell(String text, {pw.TextAlign align = pw.TextAlign.left, bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          fontSize: 10,
        ),
      ),
    );
  }

  pw.Widget _buildSummaryRow(String label, double value, {bool isTotal = false, PdfColor? color}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
              fontSize: isTotal ? 14 : 10,
            ),
          ),
          pw.Text(
            '${value.toStringAsFixed(2)} TL',
            style: pw.TextStyle(
              fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
              fontSize: isTotal ? 14 : 10,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
