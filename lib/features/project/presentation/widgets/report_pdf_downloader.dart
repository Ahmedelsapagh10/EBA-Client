import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

Future<bool> downloadReportPdf({
  required BuildContext context,
  required String url,
  required String fileName,
  required String title,
  CancelToken? cancelToken,
}) async {
  final uri = Uri.tryParse(url.trim());
  if (uri == null ||
      (uri.scheme != 'https' && uri.scheme != 'http') ||
      uri.host.isEmpty) {
    return false;
  }

  Rect? shareOrigin;
  final renderObject = context.findRenderObject();
  if (renderObject is RenderBox && renderObject.hasSize) {
    shareOrigin = renderObject.localToGlobal(Offset.zero) & renderObject.size;
  }

  try {
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final finalName = safeName.toLowerCase().endsWith('.pdf')
        ? safeName
        : '$safeName.pdf';
    final tempDir = await getTemporaryDirectory();
    final targetPath = '${tempDir.path}/$finalName';

    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 25),
        receiveTimeout: const Duration(seconds: 60),
        followRedirects: true,
      ),
    );
    await dio.download(uri.toString(), targetPath, cancelToken: cancelToken);
    if (cancelToken?.isCancelled ?? false) return false;

    final file = File(targetPath);
    if (!await file.exists() || await file.length() == 0) {
      return false;
    }

    await SharePlus.instance.share(
      ShareParams(
        subject: title,
        files: [
          XFile(targetPath, mimeType: 'application/pdf', name: finalName),
        ],
        sharePositionOrigin: shareOrigin,
      ),
    );
    return true;
  } on DioException catch (error) {
    if (CancelToken.isCancel(error)) return false;
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
