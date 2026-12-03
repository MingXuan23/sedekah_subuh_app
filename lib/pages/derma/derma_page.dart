import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:prim_derma_app/bloc/auth/login/login_bloc.dart';
import 'package:prim_derma_app/bloc/derma/derma_bloc.dart';
import 'package:prim_derma_app/models/derma.dart';
import 'package:prim_derma_app/models/user.dart';
import 'package:prim_derma_app/pages/derma/derma_function.dart';
import 'package:prim_derma_app/pages/derma/derma_webpage.dart';
import 'package:prim_derma_app/pages/theme/app_theme.dart';
import 'package:prim_derma_app/service/notification_service.dart';

class DermaPage extends StatefulWidget {
  const DermaPage({super.key});

  @override
  State<DermaPage> createState() => _DermaPageState();
}

class _DermaPageState extends State<DermaPage> {
  static List<String> headerList = [];
  static List<Derma> dermaList = [];
  static List<Derma> dermaHistoryList = [];
  List<Derma> tempDermaList = [];
  List<Derma> _baseDermaList = [];
  TextEditingController searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';

  String _timeOfDay() {
    final h = DateTime.now().hour;
    if (h >= 19 || h < 5) return 'Malam';
    if (h < 12) return 'Pagi';
    if (h < 14) return 'Tengah Hari';
    return 'Petang';
  }

  String _selectedType = '';
  late ScrollController _scrollController;

  // Custom setter for selectedType
  set selectedType(String value) {
    _selectedType = value;

    if (_selectedType == 'Sejarah Derma Anda') {
      _baseDermaList = dermaHistoryList;
    } else if (_selectedType == 'Semua') {
      _baseDermaList = dermaList;
    } else {
      _baseDermaList = _filterByDonationType(selectedType);
    }
    _applySearchFilters();
  }

  String get selectedType => _selectedType;

  Future<void> retrieveDermaHistory() async {
    var list = await Derma.getDermaHistory();
    dermaHistoryList = list;
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    retrieveDermaHistory();
    BlocProvider.of<DermaBloc>(context).add(RequestDermaList());
    searchController.addListener(_onSearchChanged);

    pendingRandomAnonDonationNotifier.addListener(_onPendingDonationChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeTriggerRandomAnonDonation();
    });
  }

  void _onPendingDonationChanged() {
    _maybeTriggerRandomAnonDonation();
  }

  @override
  void dispose() {
    pendingRandomAnonDonationNotifier.removeListener(_onPendingDonationChanged);
    _scrollController.dispose();
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = searchController.text.trim().toLowerCase();
      _applySearchFilters();
    });
  }

  void _applySearchFilters() {
    if (_searchQuery.isEmpty) {
      tempDermaList = _baseDermaList;
    } else {
      tempDermaList = _baseDermaList
          .where((x) => x.dermaName.toLowerCase().contains(_searchQuery))
          .toList();
    }
  }

  List<Derma> _filterByDonationType(String type) {
    return dermaList.where((x) => x.donationType == type).toList();
  }

  Future<void> _startDonation(Derma derma, String type) async {
    if (await User.validateLogin()) {
      var token = await User.retrieveToken();
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => DonateWebView(
          donation_id: derma.id.toString(),
          desc: type,
          token: token!,
          derma: derma,
        ),
      ));
      await retrieveDermaHistory();
    } else {
      BlocProvider.of<LoginBloc>(context).add(AutoLogin());
    }
  }

  void _maybeTriggerRandomAnonDonation() {
    if (!pendingRandomAnonDonationNotifier.value || dermaList.isEmpty) {
      return;
    }
    pendingRandomAnonDonationNotifier.value = false;
    final randomDerma = dermaList[Random().nextInt(dermaList.length)];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startDonation(randomDerma, 'Derma Tanpa Nama');
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DermaBloc, DermaState>(
      listener: (context, state) {
        if (state is DermaFetched) {
          dermaList = state.dermaList;
          headerList = state.dermaTypeList;
          headerList.sort((a, b) {
            return Random().nextInt(20) - Random().nextInt(20);
          });

          dermaList.sort((a, b) {
            return Random().nextInt(20) - Random().nextInt(20);
          });
          selectedType = headerList.isNotEmpty ? 'Semua' : '';

          setState(() {});
          _maybeTriggerRandomAnonDonation();
        } else if (state is UpdateDermaType) {
          selectedType = state.type;

          setState(() {});
        }
      },
      child: body(),
    );
  }

  Widget _searchBar() {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextField(
        controller: searchController,
        focusNode: _searchFocusNode,
        decoration: InputDecoration(
          hintText: 'Cari derma...',
          prefixIcon: Icon(Icons.search, color: cs.primary),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(
                color: cs.outline.withAlpha(128),
              )),
          suffixIcon: searchController.text.isEmpty
              ? null
              : IconButton(
                  icon: Icon(Icons.close, color: cs.primary),
                  onPressed: () {
                    searchController.clear();
                  },
                ),
        ),
      ),
    );
  }

  Widget _typeChips() {
    final hasHistory = dermaHistoryList.isNotEmpty;
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemCount: headerList.length + 1 + (hasHistory ? 1 : 0),
        itemBuilder: (context, index) {
          if (hasHistory && index == 0) {
            return _TypeCard(
              type: 'Sejarah Derma Anda',
              selected: selectedType == 'Sejarah Derma Anda',
              onPressed: () =>
                  setState(() => selectedType = 'Sejarah Derma Anda'),
            );
          }
          if (index == (hasHistory ? 1 : 0)) {
            return _TypeCard(
              type: 'Semua',
              selected: selectedType == 'Semua',
              onPressed: () => setState(() => selectedType = 'Semua'),
            );
          }
          final headerIndex = index - 1 - (hasHistory ? 1 : 0);
          return _TypeCard(
            type: headerList[headerIndex],
            selected: selectedType == headerList[headerIndex],
            onPressed: () =>
                setState(() => selectedType = headerList[headerIndex]),
          );
        },
      ),
    );
  }

  Widget body() {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _searchFocusNode.unfocus(),
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              automaticallyImplyLeading: false,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              foregroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              scrolledUnderElevation: 0,
              toolbarHeight: 64,
              expandedHeight: 160,
              titleSpacing: 20,
              shape: const RoundedRectangleBorder(side: BorderSide.none),
              title: Row(
                children: [
                  Image.asset('lib/assets/sedekahsubuh_logo.png', height: 36),
                  const SizedBox(width: 10),
                  const Text(
                    'SEDEKAH\nSUBUH',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                        color: Colors.white),
                  ),
                  const Spacer(),
                  Text(
                    DateFormat('EEEE, d MMM', 'ms_MY').format(DateTime.now()),
                    style: const TextStyle(fontSize: 13, color: Colors.white70),
                  ),
                ],
              ),
              flexibleSpace: Container(
                decoration: const BoxDecoration(
                  color: AppTheme.seed,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(36),
                    bottomRight: Radius.circular(36),
                  ),
                ),
                child: FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  background: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 16, 16),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Selamat ${_timeOfDay()}',
                              style: tt.bodyMedium!.copyWith(
                                color: const Color(0xFFDAB05C),
                                fontWeight: FontWeight.w500,
                              )),
                          Text('Jom Derma',
                              style: tt.headlineLarge!.copyWith(
                                color: Colors.white,
                                fontSize: 32,
                              )),
                          const SizedBox(height: 2),
                          Text(
                              'Satu kebaikan kecil untuk ${_timeOfDay().toLowerCase()} yang bermakna',
                              style: tt.labelSmall!.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w400,
                              )),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _PinnedHeaderDelegate(
                height: 176,
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Jenis Derma',
                              style: tt.titleLarge!.copyWith(fontSize: 20)),
                          Text(
                            '${tempDermaList.length} kempen',
                            style: tt.labelLarge!.copyWith(
                              color: cs.onSurfaceVariant.withAlpha(128),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _typeChips(),
                      const SizedBox(height: 4),
                      _searchBar(),
                    ],
                  ),
                ),
              ),
            ),
            if (tempDermaList.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    'Tiada hasil jumpai',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                    16, 0, 16, 24 + MediaQuery.of(context).padding.bottom),
                sliver: SliverList.builder(
                  itemCount: tempDermaList.length,
                  itemBuilder: (context, index) {
                    return _DermaCard(
                      derma: tempDermaList[index],
                      onDerma: () async {
                        _searchFocusNode.unfocus();
                        var result = await showDermaActionSheet(
                            context, ['Derma Dengan Nama', 'Derma Tanpa Nama']);
                        if (result == null) return;
                        await _startDonation(tempDermaList[index], result);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  _PinnedHeaderDelegate({
    required this.height,
    required this.color,
    required this.child,
  });

  final double height;
  final Color color;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Material(
      color: color,
      elevation: overlapsContent ? 2 : 0,
      shadowColor: Colors.black26,
      surfaceTintColor: Colors.transparent,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedHeaderDelegate oldDelegate) => true;
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.type,
    required this.selected,
    required this.onPressed,
  });

  final String type;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 1, end: 0),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: 1 - value,
          child: Transform.translate(
            offset: Offset(50 * value, 0),
            child: child,
          ),
        );
      },
      child: ActionChip(
        onPressed: onPressed,
        label: Text(
          type,
          style: tt.labelLarge?.copyWith(
            color: selected ? cs.surface : null,
            fontFamily: 'serif',
            fontWeight: FontWeight.w600,
          ),
        ),
        shape: RoundedRectangleBorder(
          side: BorderSide(
              color: selected ? AppTheme.seed : cs.outline.withAlpha(64)),
          borderRadius: BorderRadius.circular(18),
        ),
        backgroundColor:
            selected ? AppTheme.seed : cs.secondaryContainer.withAlpha(128),
      ),
    );
  }
}

class _DermaTypeStyle {
  const _DermaTypeStyle(this.icon);
  final IconData icon;

  static const _fallback = _DermaTypeStyle(Icons.favorite_outline);

  static const Map<String, _DermaTypeStyle> _byType = {
    'bina masjid & surau': _DermaTypeStyle(Icons.construction),
    'ipta / universiti': _DermaTypeStyle(Icons.school_outlined),
    'tahfiz': _DermaTypeStyle(Icons.menu_book_outlined),
    'pibg sekolah': _DermaTypeStyle(Icons.groups_outlined),
    'masjid': _DermaTypeStyle(Icons.mosque_outlined),
    'ngos': _DermaTypeStyle(Icons.volunteer_activism_outlined),
    'derma khas': _DermaTypeStyle(Icons.favorite_outline),
  };

  static _DermaTypeStyle of(String? typeName) {
    final key = typeName?.trim().toLowerCase() ?? '';
    return _byType[key] ?? _fallback;
  }
}

class _DermaCard extends StatelessWidget {
  const _DermaCard({required this.derma, this.onDerma});

  final Derma derma;
  final VoidCallback? onDerma;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final donationIcon = _DermaTypeStyle.of(derma.donationType);

    return Card(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: cs.outline.withAlpha(128)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: BorderSide(color: cs.primary.withAlpha(128), width: 8),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(
              top: 12.0, bottom: 12.0, left: 16.0, right: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(6)),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Icon(
                            donationIcon.icon,
                            size: 20,
                          ),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    derma.donationType,
                    style:
                        tt.titleMedium!.copyWith(fontWeight: FontWeight.w900),
                  )
                ],
              ),
              const SizedBox(height: 8),
              Text(
                derma.dermaName,
                style: tt.bodyMedium!.copyWith(
                    color: cs.onSurface.withAlpha(180),
                    fontWeight: FontWeight.w400,
                    fontSize: 14),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: onDerma,
                  style: ElevatedButton.styleFrom(
                    fixedSize: const Size.fromHeight(32),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  child: const Text('Derma'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
