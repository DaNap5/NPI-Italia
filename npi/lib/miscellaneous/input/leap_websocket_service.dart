import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'leap_event.dart';

class LeapWebSocketService {
  final String url;
  WebSocketChannel? _channel;
  final _controller = StreamController<LeapEvent>.broadcast();
  Timer? _reconnectTimer;
  bool _isDisposed = false;

  LeapWebSocketService({this.url = 'ws://127.0.0.1:8765'});

  Stream<LeapEvent> get events => _controller.stream;

  Future<void> connect() async {
    if (_isDisposed) return;
    _reconnectTimer?.cancel();
    try {
      final channel = WebSocketChannel.connect(Uri.parse(url));
      await channel.ready;
      if (_isDisposed) {
        await channel.sink.close();
        return;
      }
      _channel = channel;
      debugPrint('[LeapWS] Connesso a $url');
      _channel!.stream.listen(
        _handleMessage,
        onError: (e) {
          debugPrint('[LeapWS] Errore stream: $e');
          _scheduleReconnect();
        },
        onDone: () {
          debugPrint('[LeapWS] Connessione chiusa');
          _scheduleReconnect();
        },
      );
    } catch (e) {
      debugPrint('[LeapWS] Impossibile connettersi a $url: $e');
      _scheduleReconnect();
    }
  }

  void _handleMessage(dynamic raw) {
    final map = jsonDecode(raw as String) as Map<String, dynamic>;
    final type = map['type'] as String?;

    if (type == 'tracking') {
      _controller.add(LeapHandTracking(
        isHandDetected: map['handDetected'] as bool? ?? false,
        normalizedX: (map['x'] as num?)?.toDouble() ?? 0.5,
        normalizedY: (map['y'] as num?)?.toDouble() ?? 0.5,
        gestureProgress: (map['progress'] as num?)?.toDouble() ?? 0.0,
      ));
    } else if (type == 'gesture') {
      final name = map['gesture'] as String?;
      final parsed = LeapGestureType.values
          .where((g) => g.name == name)
          .firstOrNull;
      if (parsed != null) {
        _controller.add(LeapGestureDetected(parsed));
      }
    }
  }

  void _scheduleReconnect() {
    if (_isDisposed) return;
    _controller.add(const LeapHandTracking(isHandDetected: false));
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 2), connect);
  }

  void dispose() {
    _isDisposed = true;
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _controller.close();
  }
}