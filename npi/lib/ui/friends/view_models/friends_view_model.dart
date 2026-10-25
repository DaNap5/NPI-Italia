import 'package:flutter/foundation.dart';

import '../../../data/repositories/friends/friends_repository.dart';

class FriendsViewModel with ChangeNotifier {
  FriendsViewModel({
    required FriendsRepository friendsRepository,
  }) : _friendsRepository = friendsRepository;

  final FriendsRepository _friendsRepository;
}