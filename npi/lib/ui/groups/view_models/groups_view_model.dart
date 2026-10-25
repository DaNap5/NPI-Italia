import 'package:flutter/foundation.dart';

import '../../../data/repositories/groups/groups_repository.dart';

class GroupsViewModel with ChangeNotifier {
  GroupsViewModel({
    required GroupsRepository groupsRepository,
  }) : _groupsRepository = groupsRepository;

  final GroupsRepository _groupsRepository;
}