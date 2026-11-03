import '../../../domain/models/group.dart';
import 'groups_storage.dart';

class LeaveGroup {
  LeaveGroup({
    GroupsStorage? storage,
  }) : _storage = storage ?? GroupsStorage();

  final GroupsStorage _storage;

  Future<void> execute({
    required String groupId,
  }) async {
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

    // Si el creador abandona, se elimina el grupo.
    if (_storage.sameUsername(group.creator, username)) {
      groups.removeAt(groupIndex);
      await _storage.saveGroups(groups);
      return;
    }

    // Eliminar al usuario de la lista de integrantes.
    final remainingMembers = group.members
        .where(
          (member) => !_storage.sameUsername(member, username),
        )
        .toList();

    // Un grupo no puede existir con menos de dos integrantes
    // o sin su creador.
    final creatorStillMember = remainingMembers.any(
      (member) => _storage.sameUsername(member, group.creator),
    );

    if (remainingMembers.length < 2 || !creatorStillMember) {
      groups.removeAt(groupIndex);
    } else {
      final updatedGroup = group.copyWith(
        members: remainingMembers,
      );

      groups[groupIndex] = updatedGroup;
    }

    await _storage.saveGroups(groups);
  }
}