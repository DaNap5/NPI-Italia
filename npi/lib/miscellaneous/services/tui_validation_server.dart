import 'dart:convert';
import 'dart:io';

class TuiValidationServer {
  HttpServer? _server;
  String? _hostIp;
  String _expectedRef = '';
  void Function(String username)? _onValidated;

  bool get isRunning => _server != null;

  Future<String?> start({
    required String expectedRef,
    required void Function(String username) onValidated,
  }) async {
    await dispose();
    _expectedRef = expectedRef;
    _onValidated = onValidated;

    _hostIp = await _resolveLocalIpv4();
    _server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    _server!.listen(_handleRequest);

    final callback = 'http://${_hostIp ?? '127.0.0.1'}:${_server!.port}/tui/validate';
    return Uri(
      scheme: 'npi-tui',
      host: 'validate',
      queryParameters: {
        'ref': expectedRef,
        'callback': callback,
      },
    ).toString();
  }

  Future<void> _handleRequest(HttpRequest request) async {
    try {
      if (request.method == 'POST' && request.uri.path == '/tui/validate') {
        final body = await utf8.decoder.bind(request).join();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final ref = (data['ref'] as String? ?? '').trim();
        final username = (data['username'] as String? ?? '').trim();

        if (ref == _expectedRef && username.isNotEmpty) {
          _onValidated?.call(username);
          request.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({'ok': true, 'ref': ref, 'username': username}));
        } else {
          request.response
            ..statusCode = HttpStatus.badRequest
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({'ok': false, 'error': 'invalid_payload'}));
        }
      } else {
        request.response.statusCode = HttpStatus.notFound;
      }
    } catch (_) {
      request.response.statusCode = HttpStatus.internalServerError;
    } finally {
      await request.response.close();
    }
  }

  Future<String?> _resolveLocalIpv4() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          if (!addr.isLoopback) return addr.address;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<void> dispose() async {
    await _server?.close(force: true);
    _server = null;
  }
}