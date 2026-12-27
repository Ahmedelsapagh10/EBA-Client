import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../config/routes/app_routes.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/widgets/action_confirmation_sheet.dart';
import '../../../core/widgets/loading_shimmer.dart';
import '../../../core/widgets/request_content_state.dart';
import '../cubit/main_cubit.dart';
import '../data/model/inspection_project.dart';
import '../widget/add_project_card.dart';
import '../widget/portfolio_header.dart';
import '../widget/portfolio_loading.dart';
import '../widget/project_stage_filter.dart';
import '../widget/project_list.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  String? _language;
  bool _pullingToRefresh = false;
  MainCubit get _cubit => context.read<MainCubit>();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_loadNextPageIfNearEnd);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = context.locale.languageCode;
    if (_language != lang) {
      _language = lang;
      _cubit.load(lang);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _loadNextPageIfNearEnd() {
    if (!mounted || !_scroll.hasClients || _language == null) return;
    final state = _cubit.state;
    if (state is MainLoaded &&
        state.portfolio?.nextPage != null &&
        state.pageStatus == ProjectsPageStatus.idle &&
        _scroll.position.hasContentDimensions &&
        _scroll.position.extentAfter <= 240) {
      _cubit.loadMore(_language!);
    }
  }

  Future<void> _new(Portfolio portfolio) async {
    final result = await Navigator.pushNamed(
      context,
      Routes.request,
      arguments: portfolio,
    );
    if (!mounted) return;
    if (result != null && result != false) _search.clear();
    await _cubit.load(_language!, reset: result != null && result != false);
    if (mounted && result is InspectionProject) _open(result);
  }

  Future<void> _openNotifications(Portfolio portfolio) async {
    await Navigator.pushNamed(
      context,
      Routes.notifications,
      arguments: portfolio,
    );
    if (mounted && _language != null) {
      await _cubit.refreshUnreadCount(_language!);
    }
  }

  void _open(InspectionProject project) =>
      Navigator.pushNamed(context, Routes.project, arguments: project);

  void _refreshStatusChanged(RefreshIndicatorStatus? status) {
    final pulling = switch (status) {
      RefreshIndicatorStatus.drag ||
      RefreshIndicatorStatus.armed ||
      RefreshIndicatorStatus.snap ||
      RefreshIndicatorStatus.refresh => true,
      _ => false,
    };
    if (pulling != _pullingToRefresh) {
      setState(() => _pullingToRefresh = pulling);
    }
  }

  bool _confirming = false;

  Future<void> _confirmExit({required bool signOut}) async {
    if (_confirming || ModalRoute.isCurrentOf(context) != true) return;
    _confirming = true;
    try {
      FocusScope.of(context).unfocus();
      final confirmed = await showActionConfirmationSheet(
        context,
        icon: signOut ? Icons.logout : Icons.power_settings_new_rounded,
        title: (signOut ? 'logout' : 'exit_app').tr(),
        message: (signOut ? 'logout_message' : 'exit_app_message').tr(),
        confirmLabel: (signOut ? 'logout' : 'exit_action').tr(),
        actionColor: signOut ? AppColors.red : AppColors.primary49,
      );
      if (!confirmed || !mounted || ModalRoute.isCurrentOf(context) != true) {
        return;
      }
      if (!signOut) {
        await SystemNavigator.pop();
        return;
      }
      await _cubit.logout();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        Routes.loginRoute,
        (_) => false,
      );
    } finally {
      _confirming = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final confirmBack =
        !kIsWeb &&
        Theme.of(context).platform == TargetPlatform.android &&
        ModalRoute.of(context)?.isFirst == true;
    return PopScope<Object?>(
      canPop: !confirmBack,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && confirmBack) _confirmExit(signOut: false);
      },
      child: _buildHome(context),
    );
  }

  Widget _buildHome(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: BlocConsumer<MainCubit, MainState>(
              listener: (context, state) {
                if (state is MainLoaded &&
                    state.portfolio?.nextPage != null &&
                    state.pageStatus == ProjectsPageStatus.idle) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _loadNextPageIfNearEnd();
                  });
                }
              },
              builder: (context, state) {
                final portfolio = state.portfolio;
                final projects = state.visible;
                final useResultCount =
                    !state.hasLocalFilters &&
                    (state.serverFiltered || !state.hasActiveFilters);
                return Stack(
                  children: [
                    RefreshIndicator.noSpinner(
                      onRefresh: () => _cubit.load(_language!),
                      onStatusChange: _refreshStatusChanged,
                      child: CustomScrollView(
                        controller: _scroll,
                        physics: const AlwaysScrollableScrollPhysics(),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        slivers: [
                          PinnedHeaderSliver(
                            child: PortfolioHeader(
                              portfolio: portfolio,
                              loading:
                                  state is MainLoading && portfolio == null,
                              unreadCount: state.unreadCount,
                              onNotifications: portfolio == null
                                  ? null
                                  : () => _openNotifications(portfolio),
                              onLogout: () => _confirmExit(signOut: true),
                            ),
                          ),
                          if (state is MainLoading && portfolio == null)
                            const SliverToBoxAdapter(child: PortfolioLoading()),
                          if (state is MainError)
                            if (portfolio == null)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: RequestContentState.error(
                                  onRetry: () => _cubit.load(_language!),
                                ),
                              )
                            else
                              SliverToBoxAdapter(
                                child: RequestContentState.error(
                                  onRetry: () => _cubit.load(_language!),
                                ),
                              ),
                          if (portfolio != null) ...[
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                16,
                                16,
                                14,
                              ),
                              sliver: SliverList.list(
                                children: [
                                  TextField(
                                    controller: _search,
                                    decoration: InputDecoration(
                                      prefixIcon: const Icon(Icons.search),
                                      hintText: 'project_search'.tr(),
                                      suffixIcon: state.query.isEmpty
                                          ? null
                                          : IconButton(
                                              icon: const Icon(Icons.clear),
                                              onPressed: () {
                                                _search.clear();
                                                _cubit.search(
                                                  _language!,
                                                  '',
                                                  immediate: true,
                                                );
                                              },
                                            ),
                                    ),
                                    onChanged: (s) =>
                                        _cubit.search(_language!, s),
                                  ),
                                  ProjectStageFilter(state: state),
                                  const SizedBox(height: 6),
                                  AddProjectCard(
                                    projectCount: useResultCount
                                        ? portfolio.resultCount ??
                                              projects.length
                                        : projects.length,
                                    onTap: () => _new(portfolio),
                                  ),
                                ],
                              ),
                            ),
                            ProjectList(
                              projects: projects,
                              state: state,
                              onOpen: _open,
                              onRetry: () => _cubit.loadMore(_language!),
                              onRefresh: () => _cubit.load(_language!),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (portfolio != null &&
                        (_pullingToRefresh || state is MainLoading))
                      Positioned(
                        top: MediaQuery.paddingOf(context).top + 44,
                        left: 0,
                        right: 0,
                        child: const IgnorePointer(
                          child: Center(
                            child: LoadingShimmerBlock(
                              key: ValueKey('portfolio-refresh-shimmer'),
                              width: 64,
                              height: 5,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
