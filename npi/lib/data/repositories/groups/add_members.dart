import '../../../domain/models/group.dart';
import '../friends/friends_repository.dart';
import 'groups_storage.dart';

class AddMembers {
  AddMembers({
    GroupsStorage? storage,
    FriendsRepository? friendsRepository,
  })  : _storage = storage ?? GroupsStorage(),
        _friendsRepository =
            friendsRepository ?? FriendsRepository();

  final GroupsStorage _storage;
  final FriendsRepository _friendsRepository;

  Future<Group> execute({
    required String groupId,
    required List<String> memberUsernames,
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

    if (!_storage.sameUsername(group.creator, username)) {
      throw StateError(
        'Solo el creador del grupo puede añadir nuevos miembros.',
      );
    }

    final friends = await _friendsRepository.getFriends();

    final friendUsernames = friends
      .map((friend) => friend['username']?.toString() ?? '')
      .where((username) => username.isNotEmpty)
      .toList();

    final newMembers = [...group.members];

    for (final member in memberUsernames) {
      final isFriend = friendUsernames.any(
        (friend) => _storage.sameUsername(friend, member),
      );

      final alreadyMember = newMembers.any(
        (existing) => _storage.sameUsername(existing, member),
      );

      if (isFriend && !alreadyMember) {
        newMembers.add(member);
      }
    }

    final updatedGroup = group.copyWith(
      members: newMembers,
    );

    groups[groupIndex] = updatedGroup;

    await _storage.saveGroups(groups);

    return updatedGroup;
  }
}