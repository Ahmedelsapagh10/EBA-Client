import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../config/routes/app_routes.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/widgets/action_confirmation_sheet.dart';
import '../../../core/widgets/loading_shimmer.dart';
import '../cubit/main_cubit.dart';
import '../data/model/inspection_project.dart';
import '../widget/add_project_card.dart';
import '../widget/inspection_project_card.dart';
import '../widget/portfolio_header.dart';
import '../widget/portfolio_loading.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final _search = TextEditingController();
  String? _language;
  bool _pullingToRefresh = false;
  bool _loadingNotifications = false;
  MainCubit get _cubit => context.read<MainCubit>();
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
    _search.dispose();
    super.dispose();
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

  Future<void> _notifications() async {
    if (_loadingNotifications || _cubit.state.portfolio == null) return;
    setState(() => _loadingNotifications = true);
    final response = await _cubit.loadNotifications(_language!).whenComplete(
      () {
        if (mounted) setState(() => _loadingNotifications = false);
      },
    );
    if (!mounted ||
        response == null ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final alerts = response.toOption().toNullable();
    if (alerts == null || alerts.isEmpty) {
      final message = alerts == null ? 'service_unavailable' : 'no_alerts';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message.tr())));
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: alerts.length,
          itemBuilder: (_, i) => ListTile(title: Text(alerts[i])),
        ),
      ),
    );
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
              listener: (context, state) {},
              builder: (context, state) {
                final portfolio = state.portfolio;
                final projects = state.visible;
                return Stack(
                  children: [
                    RefreshIndicator.noSpinner(
                      onRefresh: () => _cubit.load(_language!),
                      onStatusChange: _refreshStatusChanged,
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        slivers: [
                          PinnedHeaderSliver(
                            child: PortfolioHeader(
                              portfolio: portfolio,
                              loading:
                                  state is MainLoading && portfolio == null,
                              loadingNotifications: _loadingNotifications,
                              onNotifications: _notifications,
                              onLogout: () => _confirmExit(signOut: true),
                            ),
                          ),
                          if (state is MainLoading && portfolio == null)
                            const SliverToBoxAdapter(child: PortfolioLoading()),
                          if (state is MainError)
                            SliverToBoxAdapter(
                              child: TextButton(
                                onPressed: () => _cubit.load(_language!),
                                child: Text(
                                  '${'service_unavailable'.tr()} · ${'retry'.tr()}',
                                ),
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
                                                _cubit.filter('', state.status);
                                              },
                                            ),
                                    ),
                                    onChanged: (s) =>
                                        _cubit.filter(s, state.status),
                                  ),
                                  ProjectStatusFilter(state: state),
                                  const SizedBox(height: 6),
                                  AddProjectCard(
                                    projectCount: projects.length,
                                    onTap: () => _new(portfolio),
                                  ),
                                  if (projects.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Text(
                                        (portfolio.projects.isEmpty
                                                ? 'no_projects'
                                                : 'inspection_no_projects')
                                            .tr(),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            SliverList.builder(
                              itemCount: projects.length,
                              itemBuilder: (_, i) => Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  16,
                                ),
                                child: InspectionProjectCard(
                                  key: ValueKey(projects[i].id),
                                  project: projects[i],
                                  onOpen: () => _open(projects[i]),
                                ),
                              ),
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
