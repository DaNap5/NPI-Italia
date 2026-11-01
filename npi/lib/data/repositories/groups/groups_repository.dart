import '../../../domain/models/group.dart';
import '../friends/friends_repository.dart';
import 'groups_storage.dart';
import 'create_group.dart';
import 'add_members.dart';
import 'leave_group.dart';

class GroupsRepository {
  GroupsRepository({
    GroupsStorage? storage,
    FriendsRepository? friendsRepository,
  }) : _storage = storage ?? GroupsStorage() {
    _createGroup = CreateGroup(
      storage: _storage,
      friendsRepository: friendsRepository,
    );

    _addMembers = AddMembers(
      storage: _storage,
      friendsRepository: friendsRepository,
    );

    _leaveGroup = LeaveGroup(
      storage: _storage,
    );
  }

  final GroupsStorage _storage;

  late final CreateGroup _createGroup;
  late final AddMembers _addMembers;
  late final LeaveGroup _leaveGroup;

  /// Obtiene los grupos a los que pertenece el usuario actual.
  Future<List<Group>> getGroups() async {
    final username = await _storage.getCurrentUsername();

    if (username == null) {
      return [];
    }

    final groups = await _storage.readGroups();

    return groups.where((group) {
      return group.members.any(
        (member) => _storage.sameUsername(member, username),
      );
    }).toList();
  }

  /// Crea un grupo.
  Future<Group> createGroup({
    required String name,
    required List<String> memberUsernames,
  }) {
    return _createGroup.execute(
      name: name,
      memberUsernames: memberUsernames,
    );
  }

  /// Añade miembros a un grupo existente.
  Future<Group> addMembers({
    required String groupId,
    required List<String> memberUsernames,
  }) {
    return _addMembers.execute(
      groupId: groupId,
      memberUsernames: memberUsernames,
    );
  }

  /// Permite al usuario actual abandonar un grupo.
  Future<void> leaveGroup(String groupId) {
    return _leaveGroup.execute(
      groupId: groupId,
    );
  }

  /// Elimina un grupo. Solo puede hacerlo su creador.
  Future<void> deleteGroup(String groupId) async {
    final username = await _storage.getCurrentUsername();

    if (username == null) {
      throw Exception('No hay ningún usuario conectado.');
    }

    final groups = await _storage.readGroups();

    final groupIndex = groups.indexWhere(
      (group) => group.id == groupId,
    );

    if (groupIndex == -1) {
      throw Exception('El grupo no existe.');
    }

    final group = groups[groupIndex];

    if (!_storage.sameUsername(group.creator, username)) {
      throw Exception('Solo el creador puede eliminar el grupo.');
    }

    groups.removeAt(groupIndex);

    await _storage.saveGroups(groups);
  }
}