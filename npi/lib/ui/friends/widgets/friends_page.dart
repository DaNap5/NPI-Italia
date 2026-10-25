import 'package:flutter/material.dart';

import 'package:npi/ui/friends/widgets/friends_tab.dart';
import 'package:npi/ui/friends/widgets/groups_tab.dart';


class FriendsMainPage extends StatefulWidget {
  const FriendsMainPage({super.key});

  @override
  State<FriendsMainPage> createState() => _FriendsMainPageState();
}

class _FriendsMainPageState extends State<FriendsMainPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // Datos provisionales para desarrollar la interfaz.
  // Posteriormente se obtendrán desde el repositorio.
  final List<String> _friends = [];
  final List<String> _groups = [];

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: 2,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Amigos y grupos'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(Icons.people_outline),
              text: 'Mis amigos',
            ),
            Tab(
              icon: Icon(Icons.groups_outlined),
              text: 'Mis grupos',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          FriendsTab(friends: _friends),
          GroupsTab(groups: _groups),
        ],
      ),
    );
  }
}