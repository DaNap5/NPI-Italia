import 'package:flutter/material.dart';

// --- ESTADOS DE GUARDADO ---
sealed class BookmarkState {
  const BookmarkState();
}

class BookmarkUnregistered extends BookmarkState {
  const BookmarkUnregistered();
}

class BookmarkNotSaved extends BookmarkState {
  const BookmarkNotSaved();
}

class BookmarkSaving extends BookmarkState {
  const BookmarkSaving();
}

class BookmarkSaved extends BookmarkState {
  const BookmarkSaved();
}

class BookmarkError extends BookmarkState {
  final String message;
  const BookmarkError(this.message);
}

class BookmarkDontShow extends BookmarkState{
  const BookmarkDontShow();
}

// --- WIDGET ---
class EventBookmarkWidget extends StatelessWidget {
  const EventBookmarkWidget({
    super.key,
    required this.state,
    this.onPressed,
  });

  final BookmarkState state;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      // Usuario no registrado: no ocupa espacio en el layout
      BookmarkUnregistered() => const SizedBox.shrink(),
      
      BookmarkDontShow() => const SizedBox.shrink(),

      BookmarkSaving() => const SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),

      BookmarkSaved() => IconButton(
          icon: const Icon(Icons.bookmark, color: Colors.amber),
          tooltip: 'Quitar de guardados',
          onPressed: onPressed,
        ),

      BookmarkNotSaved() => IconButton(
          icon: const Icon(Icons.bookmark_border),
          tooltip: 'Guardar evento',
          onPressed: onPressed,
        ),

      BookmarkError(:final message) => IconButton(
          icon: const Icon(Icons.error_outline, color: Colors.red),
          tooltip: message.isNotEmpty ? message : 'Error al guardar. Toca para reintentar.',
          onPressed: onPressed,
        ),
    };
  }
}