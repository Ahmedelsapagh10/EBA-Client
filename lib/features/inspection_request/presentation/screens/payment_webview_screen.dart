import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';

bool isCheckoutSuccessUrl(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null) return false;
  final path = uri.path.toLowerCase();
  final fragment = uri.fragment.toLowerCase();
  return path == '/success' ||
      path.endsWith('/success') ||
      path.contains('/success/') ||
      fragment == '/success' ||
      fragment.startsWith('/success?') ||
      fragment.endsWith('/success') ||
      fragment.contains('/success/');
}

class PaymentWebViewScreen extends StatefulWidget {
  const PaymentWebViewScreen({required this.paymentLink, super.key});

  final String paymentLink;

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController _controller;
  double _progress = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (!mounted) return;
            setState(() => _progress = progress / 100);
          },
          onUrlChange: (change) {
            final url = change.url;
            if (url != null) _checkSuccess(url);
          },
          onNavigationRequest: (request) {
            if (_checkSuccess(request.url)) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentLink));
  }

  bool _checkSuccess(String url) {
    if (_completed || !isCheckoutSuccessUrl(url)) return false;
    _completed = true;
    if (mounted) Navigator.pop(context, true);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && mounted && !_completed) {
          Navigator.pop(context, false);
        }
      },
      child: Scaffold(
        backgroundColor: colors.surface,
        appBar: AppBar(
          title: Text('checkout_title'.tr()),
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.close),
            onPressed: () {
              if (!_completed) Navigator.pop(context, false);
            },
          ),
          bottom: _progress < 1
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(3),
                  child: LinearProgressIndicator(
                    value: _progress == 0 ? null : _progress,
                    color: AppColors.secondPrimary,
                    backgroundColor: colors.borderColor,
                  ),
                )
              : null,
        ),
        body: WebViewWidget(controller: _controller),
      ),
    );
  }
}
