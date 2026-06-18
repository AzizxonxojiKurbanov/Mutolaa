import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mutolaa/presenter/home/widgets/CategoryUI.dart';
import 'package:mutolaa/utils/AppColors.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfReaderScreen extends StatelessWidget {
  final BookUI book;

  const PdfReaderScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: MyCol.background,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: MyCol.background,
      appBar: AppBar(
        backgroundColor: MyCol.background,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: book.pdfUrl.isEmpty
          ? const _MissingPdf()
          : SfPdfViewer.network(book.pdfUrl),
    );
  }
}

class _MissingPdf extends StatelessWidget {
  const _MissingPdf();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Bu kitob uchun PDF fayl topilmadi.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      ),
    );
  }
}
