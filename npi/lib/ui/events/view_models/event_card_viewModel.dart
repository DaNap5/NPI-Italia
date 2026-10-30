import 'package:flutter/foundation.dart';
import 'package:npi/data/repositories/user/user_repository.dart';
import 'package:npi/ui/events/widgets/event_bookmark_widget.dart';

class EventCardViewModel with ChangeNotifier {
  EventCardViewModel({
    required String eventId,
    UserRepository? userRepository,
  })  : _eventId = eventId,
        _userRepository = userRepository ?? UserRepository();

  final String _eventId;
  final UserRepository _userRepository;

  BookmarkState _bookmarkState = const BookmarkNotSaved();
  BookmarkState get bookmarkState => _bookmarkState;

  /// Carga el estado inicial de guardado para la tarjeta
  Future<void> loadBookmarkState() async {
    try {
      final String? username = await _userRepository.getUserSession();
      if (username == null || username.trim().isEmpty) {
        _bookmarkState = const BookmarkUnregistered();
        return;
      }

      final userEventIDs = await _userRepository.getUserEventIDs(username);
      final isSaved = userEventIDs?.contains(_eventId) ?? false;

      _bookmarkState = isSaved
          ? const BookmarkSaved()
          : const BookmarkNotSaved();
    } catch (e) {
      _bookmarkState = BookmarkError('Error al consultar estado: $e');
    } finally {
      notifyListeners();
    }
  }

  /// Guarda o elimina el evento de la lista del usuario
  Future<void> toggleBookmark() async {
    // Evita acciones repetidas si está cargando o no registrado
    if (_bookmarkState is BookmarkUnregistered || _bookmarkState is BookmarkSaving) {
      return;
    }

    final previousState = _bookmarkState;
    _bookmarkState = const BookmarkSaving();
    notifyListeners();

    try {
      final String? username = await _userRepository.getUserSession();
      if (username == null || username.trim().isEmpty) {
        _bookmarkState = const BookmarkUnregistered();
        return;
      }

      if (previousState is BookmarkSaved) {
        await _userRepository.removeUserEvent(username, _eventId);
        _bookmarkState = const BookmarkNotSaved();
      } else {
        await _userRepository.saveUserEvent(username, _eventId);
        _bookmarkState = const BookmarkSaved();
      }
    } catch (e) {
      _bookmarkState = BookmarkError('No se pudo actualizar: $e');
    } finally {
      notifyListeners();
    }
  }
}