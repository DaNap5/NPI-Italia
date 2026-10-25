import 'package:flutter/material.dart';

import 'package:npi/ui/friends/widgets/friends_tab.dart';
import 'package:npi/ui/groups/widgets/groups_tab.dart';

class FriendsGroupPage extends StatefulWidget {
  const FriendsGroupPage({super.key});

  @override
  State<FriendsGroupPage> createState() => _FriendsGroupPageState();
}

class _FriendsGroupPageState extends State<FriendsGroupPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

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
        children: const [
          FriendsTab(),
          GroupsTab(),
        ],
      ),
    );
  }
}