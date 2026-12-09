import 'dart:typed_data';
import 'package:flutter/material.dart';

class WebPdfViewer extends StatelessWidget {
  final Uint8List bytes;
  const WebPdfViewer({super.key, required this.bytes});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Visor Web no disponible'));
  }
}
