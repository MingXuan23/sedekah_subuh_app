import 'package:flutter/material.dart';
import 'package:prim_derma_app/pages/derma/derma_page.dart';
import 'package:prim_derma_app/pages/info/info_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static int selectedTab = 0;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: HomePage.selectedTab,
        children: const [DermaPage(), InfoPage()],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Colors.black26, width: 1)),
        ),
        child: BottomNavigationBar(
          items: [
            BottomNavigationBarItem(
                icon: Icon(
                  HomePage.selectedTab == 0
                      ? Icons.favorite
                      : Icons.favorite_border_rounded,
                ),
                label: 'Derma'),
            BottomNavigationBarItem(
                icon: Icon(
                  HomePage.selectedTab == 1
                      ? Icons.person
                      : Icons.person_outline,
                ),
                label: 'Profil')
          ],
          currentIndex: HomePage.selectedTab,
          onTap: (value) {
            HomePage.selectedTab = value;
            setState(() {});
          },
        ),
      ),
    );
  }
}
