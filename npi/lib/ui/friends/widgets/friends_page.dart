import 'package:flutter/material.dart';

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
          _buildFriendsTab(),
          _buildGroupsTab(),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // FRIENDS TAB
  // --------------------------------------------------

  Widget _buildFriendsTab() {
    if (_friends.isEmpty) {
      return _buildEmptyState(
        icon: Icons.people_outline,
        title: 'Todavía no tienes amigos',
        description:
            'Cuando añadas amigos, aparecerán aquí.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _friends.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1),
      itemBuilder: (context, index) {
        final friend = _friends[index];

        return ListTile(
          leading: CircleAvatar(
            child: Text(
              friend.isNotEmpty
                  ? friend[0].toUpperCase()
                  : '?',
            ),
          ),
          title: Text(friend),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            // Más adelante podremos abrir el perfil
            // del amigo seleccionado.
          },
        );
      },
    );
  }

  // --------------------------------------------------
  // GROUPS TAB
  // --------------------------------------------------

  Widget _buildGroupsTab() {
    if (_groups.isEmpty) {
      return _buildEmptyState(
        icon: Icons.groups_outlined,
        title: 'Todavía no perteneces a ningún grupo',
        description:
            'Cuando formes parte de un grupo, aparecerá aquí.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _groups.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1),
      itemBuilder: (context, index) {
        final group = _groups[index];

        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.groups_outlined),
          ),
          title: Text(group),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            // Más adelante podremos abrir los detalles
            // del grupo seleccionado.
          },
        );
      },
    );
  }

  // --------------------------------------------------
  // EMPTY STATE
  // --------------------------------------------------

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}