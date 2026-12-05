import 'dart:async';
import 'dart:io';

import '../models/comedor_cart_item.dart';

class KioskQrServerPlatform {
  HttpServer? _server;
  String? _localIpv4;
  int _port = 8766;

  bool get isRunning => _server != null;
  int get port => _port;

  Future<void> start() async {
    if (_server != null) return;
    try {
      _localIpv4 = await _resolveLocalIpv4();
      _server = await HttpServer.bind(InternetAddress.anyIPv4, _port);
      _port = _server!.port;
      unawaited(_listen());
    } catch (_) {
      _server = null;
    }
  }

  Future<void> _listen() async {
    final server = _server;
    if (server == null) return;
    await for (final request in server) {
      try {
        request.response.headers.contentType = ContentType.html;
        request.response.write(mobileOrderCheckoutHtml);
        await request.response.close();
      } catch (_) {
        // Ignora conexiones cerradas por el cliente
      }
    }
  }

  Uri buildCartOrderUri({
    required String orderCode,
    required List<ComedorCartItem> items,
    required bool isTakeaway,
  }) {
    final totalAmount = items.fold<double>(
      0,
      (sum, item) => sum + item.subtotal,
    );
    final totalCount = items.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );
    final encodedItems = items
        .map(
          (item) =>
              '${item.quantity}x ${item.product.name} (${item.subtotal.toStringAsFixed(2)})',
        )
        .join('|');
    final allergenSet = <String>{};
    for (final item in items) {
      allergenSet.addAll(item.product.allergens);
    }

    final query = <String, String>{
      'code': orderCode,
      'mode': isTakeaway ? 'Para llevar' : 'Para tomar aquí',
      'count': totalCount.toString(),
      'items': encodedItems,
      'total': totalAmount.toStringAsFixed(2),
      'allergens': allergenSet.isEmpty ? 'Ninguno' : allergenSet.join(', '),
    };

    if (_server != null && _localIpv4 != null) {
      return Uri(
        scheme: 'http',
        host: _localIpv4,
        port: _port,
        path: '/pedido',
        queryParameters: query,
      );
    }

    return Uri(
      scheme: 'https',
      host: 'comedores.ugr.es',
      path: '/pedido-rapido',
      queryParameters: query,
    );
  }

  Future<String?> _resolveLocalIpv4() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final interface in interfaces) {
        for (final addr in interface.addresses) {
          final ip = addr.address;
          if (!ip.startsWith('169.254.')) {
            return ip;
          }
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> dispose() async {
    final server = _server;
    _server = null;
    await server?.close(force: true);
  }

  static const String mobileOrderCheckoutHtml = r'''
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Comedor UGR · Pedido Completo Sin Registro</title>
  <style>
    :root {
      --bg: #08101e;
      --card: #111c33;
      --accent: #ffbe47;
      --text: #f8fafc;
      --muted: #cbd5e1;
      --border: rgba(255, 255, 255, 0.16);
      --ok: #22c55e;
    }
    * { box-sizing: border-box; font-family: system-ui, -apple-system, sans-serif; }
    body {
      margin: 0;
      background: var(--bg);
      color: var(--text);
      min-height: 100vh;
      display: flex;
      justify-content: center;
      padding: 20px 16px 36px;
    }
    .container { width: 100%; max-width: 440px; }
    .badge {
      display: inline-block;
      background: rgba(255, 190, 71, 0.16);
      color: #ffe082;
      border: 1px solid var(--accent);
      border-radius: 999px;
      padding: 5px 12px;
      font-size: 12px;
      font-weight: 700;
      letter-spacing: 0.4px;
    }
    h1 { font-size: 24px; margin: 12px 0 4px; }
    p.sub { color: var(--muted); font-size: 14px; margin: 0 0 18px; }
    .card {
      background: var(--card);
      border: 1px solid var(--border);
      border-radius: 20px;
      padding: 18px;
      margin-bottom: 16px;
    }
    .row {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin: 8px 0;
      gap: 12px;
    }
    .label { color: var(--muted); font-size: 14px; }
    .val { font-weight: 700; font-size: 15px; text-align: right; }
    .items-list {
      border-top: 1px solid var(--border);
      border-bottom: 1px solid var(--border);
      margin: 12px 0;
      padding: 10px 0;
    }
    .item-line {
      display: flex;
      justify-content: space-between;
      font-size: 14.5px;
      font-weight: 600;
      padding: 6px 0;
    }
    .total-box {
      margin-top: 10px;
      display: flex;
      justify-content: space-between;
      align-items: baseline;
    }
    .total-price { font-size: 26px; font-weight: 800; color: var(--accent); }
    .allergen {
      background: #2b1d04;
      border: 1px solid #ffca28;
      color: #ffecb3;
      border-radius: 12px;
      padding: 10px 12px;
      font-size: 13px;
      font-weight: 600;
      margin-top: 12px;
    }
    .pay-btn {
      width: 100%;
      border: none;
      border-radius: 16px;
      padding: 15px;
      font-size: 16px;
      font-weight: 800;
      cursor: pointer;
      background: var(--accent);
      color: #08101e;
      margin-top: 8px;
    }
    .pay-alt {
      width: 100%;
      border: 1px solid var(--border);
      border-radius: 16px;
      padding: 13px;
      font-size: 15px;
      font-weight: 700;
      cursor: pointer;
      background: #182744;
      color: var(--text);
      margin-top: 10px;
    }
    .ticket {
      display: none;
      text-align: center;
      border: 2px solid var(--ok);
    }
    .pickup-code {
      font-size: 40px;
      font-weight: 900;
      letter-spacing: 2px;
      color: #86efac;
      margin: 10px 0;
    }
    .step-pill {
      background: rgba(34, 197, 94, 0.16);
      color: #bbf7d0;
      border: 1px solid var(--ok);
      border-radius: 999px;
      padding: 6px 14px;
      font-size: 13px;
      font-weight: 700;
      display: inline-block;
      margin-top: 8px;
    }
  </style>
</head>
<body>
  <div class="container">
    <span class="badge">COMEDOR UGR · SIN INICIO DE SESIÓN</span>
    <h1>Resumen de tu pedido</h1>
    <p class="sub">Escaneado desde el tótem ETSIIT · Pago como invitado</p>

    <div class="card">
      <div class="row">
        <span class="label">Modalidad</span>
        <span class="val" id="p-mode">Para tomar aquí</span>
      </div>
      <div class="row">
        <span class="label">Artículos</span>
        <span class="val" id="p-count">1</span>
      </div>
      <div class="items-list" id="p-items"></div>
      <div class="allergen" id="p-allergens">Alérgenos: Ninguno</div>
      <div class="total-box">
        <span class="label" style="font-size:16px;font-weight:700;">Total a pagar</span>
        <span class="total-price" id="p-total">0,00 €</span>
      </div>
    </div>

    <div id="payment-actions">
      <button class="pay-btn" onclick="confirmOrder('Bizum / Pago Móvil')">
        Confirmar y pagar sin cuenta
      </button>
      <button class="pay-alt" onclick="confirmOrder('Tarjeta Contactless')">
        Pagar con Tarjeta / Wallet
      </button>
    </div>

    <div class="card ticket" id="ticket-card">
      <div style="font-size:14px;color:#cbd5e1;">NÚMERO DE RECOGIDA EN BARRA</div>
      <div class="pickup-code" id="t-code">UGR-101</div>
      <div id="t-summary" style="font-size:15px;font-weight:700;margin-bottom:6px;"></div>
      <div id="t-method" style="font-size:13px;color:#cbd5e1;"></div>
      <div class="step-pill">✓ Pedido completo enviado a cocina</div>
    </div>
  </div>

  <script>
    const q = new URLSearchParams(window.location.search);
    const code = q.get('code') || 'UGR-101';
    const mode = q.get('mode') || 'Para tomar aquí';
    const count = q.get('count') || '1';
    const total = (q.get('total') || '0.00').replace('.', ',') + ' €';
    const allergens = q.get('allergens') || 'Ninguno';
    const rawItems = q.get('items') || '';

    document.getElementById('p-mode').textContent = mode;
    document.getElementById('p-count').textContent = count + ' uds.';
    document.getElementById('p-allergens').textContent = 'Alérgenos del pedido: ' + allergens;
    document.getElementById('p-total').textContent = total;

    const listEl = document.getElementById('p-items');
    const entries = rawItems ? rawItems.split('|') : [];
    entries.forEach((entry) => {
      const div = document.createElement('div');
      div.className = 'item-line';
      const match = entry.match(/^(.*)\s+\(([\d.]+)\)$/);
      if (match) {
        div.innerHTML = '<span>' + match[1] + '</span><span>' + match[2].replace('.', ',') + ' €</span>';
      } else {
        div.textContent = entry;
      }
      listEl.appendChild(div);
    });

    function confirmOrder(method) {
      document.getElementById('payment-actions').style.display = 'none';
      const ticket = document.getElementById('ticket-card');
      ticket.style.display = 'block';
      document.getElementById('t-code').textContent = code;
      document.getElementById('t-summary').textContent = count + ' artículos · ' + mode + ' (' + total + ')';
      document.getElementById('t-method').textContent = 'Pagado como invitado · ' + method;
    }
  </script>
</body>
</html>
''';
}
