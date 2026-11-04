import '../../../domain/models/group.dart';
import '../friends/friends_repository.dart';
import 'groups_storage.dart';

class CreateGroup {
  CreateGroup({
    GroupsStorage? storage,
    FriendsRepository? friendsRepository,
  })  : _storage = storage ?? GroupsStorage(),
        _friendsRepository =
            friendsRepository ?? FriendsRepository();

  final GroupsStorage _storage;
  final FriendsRepository _friendsRepository;

  Future<Group> execute({
    required String name,
    required List<String> memberUsernames,
  }) async {
    final username = await _storage.getCurrentUsername();

    if (username == null) {
      throw Exception('No hay ningún usuario conectado.');
    }

    final groups = await _storage.readGroups();

    // Comprobar que no exista otro grupo con el mismo nombre.
    final groupAlreadyExists = groups.any(
      (group) => _storage.sameUsername(group.name, name),
    );

    if (groupAlreadyExists) {
      throw ArgumentError('Ya existe un grupo con ese nombre.');
    }

    final friends = await _friendsRepository.getFriends();

    final friendUsernames = friends
        .map((friend) => friend['username']?.toString() ?? '')
        .where((username) => username.isNotEmpty)
        .toList();

    final validMembers = memberUsernames.where((member) {
      return friendUsernames.any(
        (friend) => _storage.sameUsername(friend, member),
      );
    }).toList();

    final members = <String>[username];

    for (final member in validMembers) {
      if (!members.any(
        (existing) => _storage.sameUsername(existing, member),
      )) {
        members.add(member);
      }
    }

    final group = Group(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      creator: username,
      members: members,
    );
    
    groups.add(group);

    await _storage.saveGroups(groups);

    return group;
  }
}