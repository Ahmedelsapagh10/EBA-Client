import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../data/model/inspection_order.dart';
import 'order_form_style.dart';

typedef LookupPageLoader =
    Future<PaginatedResult<LookupItem>> Function(int page, String query);

Future<LookupItem?> showPaginatedLookupSheet(
  BuildContext context, {
  required String title,
  required String language,
  required LookupPageLoader loadPage,
  List<LookupItem> initialItems = const [],
  bool initialHasMore = true,
  int? selectedId,
}) {
  return showModalBottomSheet<LookupItem>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _PaginatedLookupSheet(
      title: title,
      language: language,
      loadPage: loadPage,
      initialItems: initialItems,
      initialHasMore: initialHasMore,
      selectedId: selectedId,
    ),
  );
}

class _PaginatedLookupSheet extends StatefulWidget {
  const _PaginatedLookupSheet({
    required this.title,
    required this.language,
    required this.loadPage,
    required this.initialItems,
    required this.initialHasMore,
    required this.selectedId,
  });

  final String title;
  final String language;
  final LookupPageLoader loadPage;
  final List<LookupItem> initialItems;
  final bool initialHasMore;
  final int? selectedId;

  @override
  State<_PaginatedLookupSheet> createState() => _PaginatedLookupSheetState();
}

class _PaginatedLookupSheetState extends State<_PaginatedLookupSheet> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  Timer? _debounce;

  late List<LookupItem> _items;
  int _page = 1;
  late bool _hasMore;
  bool _loading = false;
  bool _loadingMore = false;
  bool _failed = false;
  String _query = '';
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _items = [...widget.initialItems];
    _hasMore = widget.initialItems.isEmpty ? true : widget.initialHasMore;
    _scroll.addListener(_onScroll);
    if (_items.isEmpty) {
      _load(reset: true);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients || _loading || _loadingMore || !_hasMore) return;
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 160) {
      _load(reset: false);
    }
  }

  void _onSearchChanged(String raw) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      final trimmed = raw.trim();
      if (trimmed == _query) return;
      _query = trimmed;
      if (_query.isEmpty && widget.initialItems.isNotEmpty) {
        _generation++;
        setState(() {
          _items = [...widget.initialItems];
          _page = 1;
          _hasMore = widget.initialHasMore;
          _loading = false;
          _loadingMore = false;
          _failed = false;
        });
        return;
      }
      _load(reset: true);
    });
  }

  Future<void> _load({required bool reset}) async {
    final targetPage = reset ? 1 : _page + 1;
    final generation = ++_generation;
    setState(() {
      _failed = false;
      if (reset) {
        _loading = true;
        _loadingMore = false;
      } else {
        _loadingMore = true;
      }
    });
    try {
      final result = await widget.loadPage(targetPage, _query);
      if (!mounted || generation != _generation) return;
      setState(() {
        if (reset) {
          _items = [...result.items];
        } else {
          final seen = {for (final item in _items) item.id};
          _items = [
            ..._items,
            for (final item in result.items)
              if (seen.add(item.id)) item,
          ];
        }
        _page = result.currentPage;
        _hasMore = result.hasMore;
        _loading = false;
        _loadingMore = false;
      });
    } on ServerException {
      if (!mounted || generation != _generation) return;
      setState(() {
        _failed = true;
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final height = MediaQuery.sizeOf(context).height * 0.72;
    return SizedBox(
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      color: requestTitleColor(context),
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _search,
              onChanged: _onSearchChanged,
              decoration:
                  orderFieldDecoration(
                    context,
                    'lookup_search'.tr(),
                    null,
                  ).copyWith(
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _search.clear();
                              _onSearchChanged('');
                              setState(() {});
                            },
                          ),
                  ),
            ),
          ),
          Divider(height: 1, color: colors.borderColor),
          Expanded(child: _buildBody(colors)),
        ],
      ),
    );
  }

  Widget _buildBody(dynamic colors) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: LoadingShimmer(
          child: Column(
            spacing: 12,
            children: [
              ShimmerBlock(height: 44, radius: 10),
              ShimmerBlock(height: 44, radius: 10),
              ShimmerBlock(height: 44, radius: 10),
              ShimmerBlock(height: 44, radius: 10),
            ],
          ),
        ),
      );
    }

    if (_failed && _items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Icon(Icons.cloud_off_rounded, color: colors.error, size: 32),
              Text(
                'service_unavailable'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.textSecondary),
              ),
              FilledButton.icon(
                onPressed: () => _load(reset: true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary49,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text('retry'.tr()),
              ),
            ],
          ),
        ),
      );
    }

    if (_items.isEmpty) {
      return Center(
        child: Text(
          'lookup_empty'.tr(),
          style: TextStyle(color: colors.textSecondary),
        ),
      );
    }

    final footerCount = (_loadingMore || _failed) ? 1 : 0;
    return ListView.separated(
      controller: _scroll,
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemCount: _items.length + footerCount,
      separatorBuilder: (_, _) => Divider(height: 1, color: colors.borderColor),
      itemBuilder: (context, index) {
        if (index >= _items.length) {
          if (_failed) {
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: TextButton.icon(
                  onPressed: () => _load(reset: false),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text('retry'.tr()),
                ),
              ),
            );
          }
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              ),
            ),
          );
        }
        final item = _items[index];
        final selected = item.id == widget.selectedId;
        return ListTile(
          title: Text(
            item.localizedName(widget.language),
            style: TextStyle(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppColors.primary49 : colors.textPrimary,
            ),
          ),
          trailing: selected
              ? Icon(Icons.check_circle, color: colors.secondary, size: 20)
              : null,
          onTap: () => Navigator.pop(context, item),
        );
      },
    );
  }
}
