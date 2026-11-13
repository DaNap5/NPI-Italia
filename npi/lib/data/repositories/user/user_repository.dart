import 'package:flutter/material.dart';
import 'package:npi/data/repositories/user/user_accounts.dart';
import 'package:npi/data/repositories/user/user_events.dart';
import 'package:npi/data/repositories/user/user_session.dart';

class UserRepository with ChangeNotifier, UserAccounts, UserSession, UserEvents{
  static final UserRepository _instance = UserRepository._internal();

  factory UserRepository() {
    return _instance;
  }

  UserRepository._internal();
}