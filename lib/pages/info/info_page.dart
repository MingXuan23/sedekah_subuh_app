import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prim_derma_app/bloc/auth/login/login_bloc.dart';
import 'package:prim_derma_app/bloc/info/info_bloc.dart';
import 'package:prim_derma_app/models/donation_streak.dart';
import 'package:prim_derma_app/models/user.dart';
import 'package:prim_derma_app/pages/widget_tree/home_page.dart';
import 'package:prim_derma_app/repo/env_variable.dart';
import 'package:prim_derma_app/widget/message_widget.dart';
import 'package:url_launcher/url_launcher.dart';

class InfoPage extends StatefulWidget {
  const InfoPage({super.key});

  @override
  State<InfoPage> createState() => _InfoPageState();
}

class _InfoPageState extends State<InfoPage> {
  late DonationStreak? prim_medal;
  late DonationStreak? sedekah_subuh;
  late int donationToday;
  String? code;
  static const List<String> dailyQuotes = [
    'Mulakan hari dengan senyuman',
    'Kebaikan kecil, impak besar',
    'Kongsi rezeki, semai bahagia',
    'Sedikit diberi, besar ertinya',
    'Budi tidak ternilai harganya',
    'Rezeki dikongsi, berkat menanti',
    'Ikhlas memberi, manfaat abadi',
    'Kecil di mata, besar di hati',

    ///
    'Murah rezeki, tenang di hati',
    'Setiap sumbangan, seribu makna',
    'Senyuman anda sedekah terbaik',
    'Niat yang baik membawa berkat',
    'Berbuat baiklah tanpa jemu',
    'Hati yang ikhlas menenangkan',
    'Indahnya hidup kerana berbakti',
  ];
  static const List<String> donationStreakQuotes = [
    'Mulakan pagi dengan sumbangan',
    'Satu sumbangan, seribu makna',
    'Dua sumbangan, makin ceria',
    'Kebaikan berganda, berkat tiba',
  ];

  List<String> getDailyQuotes({int count = 2}) {
    final now = DateTime.now();
    final seed = now.year * 10000 + now.month * 100 + now.day;

    final shuffled = List<String>.from(dailyQuotes)..shuffle(Random(seed));
    return shuffled.take(count).toList();
  }

  @override
  void initState() {
    super.initState();
    BlocProvider.of<InfoBloc>(context).add(requestInfoData());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<InfoBloc, InfoState>(
      listener: (context, state) {
        if (state is InfoLoading) {
          showLoadingWidget(context);
        } else {
          endLoadingWidget();
        }

        if (state is InfoMismatchToken) {
          code = null;
          if (HomePage.selectedTab == 1) {
            showPrimMessageDialog(context, "Ralat, Tiada Rekod",
                "Sila aktifkan akaun anda dan login semula.");
          }
        } else if (state is InfoFetched) {
          code = state.code;
          prim_medal = DonationStreak.primMedal;
          sedekah_subuh = DonationStreak.sedekahSubuh;
          donationToday = DonationStreak.donationToday;
        }

        setState(() {});
      },
      child: body(),
    );
  }

  Widget body() {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final todayQuotes = getDailyQuotes();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Placeholder for your information
                      if (code != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _PointsIndicator(
                              points: DonationStreak.prim_point,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Medal Sedekah',
                              style: tt.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            _ProgressIndicator(
                              streak: prim_medal,
                              icon: Icons.workspace_premium_outlined,
                              label: 'Prim Medal',
                              quote: todayQuotes[0],
                            ),
                            _ProgressIndicator(
                              streak: sedekah_subuh,
                              icon: Icons.favorite_outline,
                              label: 'Sedekah Subuh',
                              quote: todayQuotes[1],
                            ),
                            _ProgressIndicator(
                              todayStreak: donationToday,
                              label: 'Derma Hari Ini',
                              quote: donationStreakQuotes[donationToday],
                            ),
                            const SizedBox(height: 4),
                          ],
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.only(top: 36, bottom: 48),
                          child: Column(
                            children: [
                              Icon(Icons.lock_outline,
                                  size: 48, color: cs.outline),
                              const SizedBox(height: 8),
                              Text(
                                'Akaun belum diaktifkan',
                                style: tt.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Aktifkan akaun anda untuk melihat mata ganjaran dan medal sedekah.',
                                style: tt.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),

                      _AccountSection(code: code),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PointsIndicator extends StatelessWidget {
  const _PointsIndicator({required this.points});

  final double points;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final screenWidth = MediaQuery.sizeOf(context).width;

    final double badgeSize = (screenWidth * 0.24).clamp(76.0, 108.0);
    final double iconSize = badgeSize * 0.45;

    return Container(
      decoration: BoxDecoration(
          color: cs.primaryContainer, borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mata Ganjaran PRIM Anda',
                      style: tt.titleMedium!.copyWith(fontFamily: 'serif'),
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: points.toString(),
                            style: tt.headlineLarge,
                          ),
                          TextSpan(
                            text: ' pts',
                            style: tt.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Kumpul mata dari sumbangan anda',
                      style: tt.labelLarge,
                    ),
                  ],
                ),
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  Transform.rotate(
                    angle: 1.5708,
                    child: Icon(
                      Icons.hexagon,
                      size: badgeSize,
                      color: const Color(0xFFFFECB4),
                      shadows: const [
                        Shadow(
                          color: Color.fromARGB(64, 0, 0, 0),
                          offset: Offset(2, -2),
                          blurRadius: 4,
                        )
                      ],
                    ),
                  ),
                  Icon(
                    Icons.emoji_events_outlined,
                    size: iconSize,
                  )
                ],
              )
            ],
          )
        ],
      ),
    );
  }
}

class _ProgressIndicator extends StatelessWidget {
  const _ProgressIndicator({
    this.streak,
    this.icon,
    this.todayStreak,
    required this.label,
    required this.quote,
  });

  final DonationStreak? streak;
  final IconData? icon;
  final int? todayStreak;
  final String label;
  final String quote;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
          color: todayStreak == null ? Colors.white : const Color(0xFFFFF0C9),
          gradient: todayStreak == null
              ? null
              : const LinearGradient(colors: [
                  Color(0xFFFFE8A9),
                  Color(0xFFFFF0C9),
                  Color(0xFFD4B8F0)
                ], begin: Alignment.topLeft, end: Alignment.bottomRight),
          border: BoxBorder.all(
              color: todayStreak == null
                  ? cs.outline.withAlpha(128)
                  : Colors.transparent),
          borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Stack(
                children: [
                  CircleAvatar(
                    backgroundColor: const Color(0xFFFFFAE9),
                    radius: 28,
                    child: todayStreak == null
                        ? Icon(
                            icon,
                            size: 32,
                          )
                        : Text(
                            todayStreak.toString(),
                            style: tt.headlineLarge!.copyWith(
                                fontSize: 32, fontWeight: FontWeight.w600),
                          ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: tt.titleMedium!
                          .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
                  todayStreak == null
                      ? Text(
                          '${streak?.currentStreak ?? '0'}/${streak?.streakDays ?? '40'} Hari',
                          style: tt.titleMedium!.copyWith(
                            color: const Color(0xFFB66D27),
                            height: 1,
                            fontSize: 14,
                          ),
                        )
                      : const SizedBox.shrink(),
                  Text(
                    quote,
                    style: tt.labelSmall!.copyWith(
                        color: const Color(0xFF54472E),
                        fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _AccountSection extends StatelessWidget {
  const _AccountSection({this.code});
  final String? code;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final lineColor = cs.outline.withAlpha(128);

    Future<void> logout() async {
      bool result = await showPrimConfirmationDialog(
          context, ' LOG OUT ? ', 'Adakah anda pasti untuk logout?');
      if (result && context.mounted) {
        BlocProvider.of<LoginBloc>(context).add(LogoutRequested());
      }
    }

    void openPrimWeb() async {
      Uri uri = Uri.parse(PRIM__PROFILE_URL);
      var token = await User.retrieveToken();
      await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
        webViewConfiguration: WebViewConfiguration(
          headers: <String, String>{
            'Authorization': 'Bearer $token',
          },
        ),
      );
    }

    Widget accountTile({
      required IconData leadingIcon,
      required String title,
      String? subtitle,
      required IconData trailingIcon,
      bool isLogOut = false,
      required VoidCallback action,
    }) {
      return Column(
        children: [
          ListTile(
            minTileHeight: 68,
            visualDensity: VisualDensity.comfortable,
            leading: CircleAvatar(
              backgroundColor: cs.primaryContainer,
              child: Icon(
                leadingIcon,
                color: isLogOut ? cs.outline : cs.primary,
              ),
            ),
            title: Text(
              title,
              style: tt.titleMedium!.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isLogOut ? cs.outline : null),
            ),
            subtitle: subtitle != null
                ? Text(
                    subtitle,
                    style: tt.labelSmall,
                  )
                : null,
            trailing: Icon(
              trailingIcon,
              color: isLogOut ? cs.outline : cs.primary,
            ),
            onTap: action,
          ),
          isLogOut
              ? const SizedBox.shrink()
              : Divider(color: lineColor, height: 0)
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tetapan',
          style: tt.titleLarge,
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: lineColor),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              accountTile(
                leadingIcon: Icons.person_outline,
                title: code == null ? 'Aktif Akaun Saya' : 'Akaun Saya',
                subtitle: code == null ? null : 'Lihat dan urus butiran akaun',
                trailingIcon: Icons.open_in_new,
                action: openPrimWeb,
              ),
              accountTile(
                leadingIcon: Icons.sync,
                title: 'Kemas Kini',
                trailingIcon: Icons.chevron_right_rounded,
                action: () =>
                    BlocProvider.of<InfoBloc>(context).add(requestInfoData()),
              ),
              accountTile(
                leadingIcon: Icons.logout_rounded,
                title: 'Log Keluar',
                trailingIcon: Icons.chevron_right_rounded,
                isLogOut: true,
                action: logout,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
