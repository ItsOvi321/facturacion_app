import 'dart:typed_data';
import 'dart:html' as html;
import 'package:flutter/material.dart';

class WebPdfViewer extends StatefulWidget {
  final Uint8List bytes;
  const WebPdfViewer({super.key, required this.bytes});

  @override
  State<WebPdfViewer> createState() => _WebPdfViewerState();
}

class _WebPdfViewerState extends State<WebPdfViewer> {
  @override
  void initState() {
    super.initState();
    final blob = html.Blob([widget.bytes], 'application/pdf');
    final url = html.Url.createObjectUrlFromBlob(blob);
    // Inyectamos el PDF en el DOM
    html.window.document.getElementById('pdf-container')?.innerHtml =
        '<iframe src="$url" width="100%" height="100%" style="border: none;"></iframe>';
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: 'pdf-container');
  }
}
