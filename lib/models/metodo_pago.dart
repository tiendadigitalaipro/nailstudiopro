import 'package:flutter/material.dart';

enum Moneda { usd, bs, mix }

class MetodoPago {
  final String nombre;
  final IconData icon;
  final Moneda moneda;

  const MetodoPago({required this.nombre, required this.icon, required this.moneda});
}

/// Réplica exacta de METODOS_PAGO en barberia-pro.html
const List<MetodoPago> metodosPago = [
  MetodoPago(nombre: 'Efectivo \$', icon: Icons.attach_money, moneda: Moneda.usd),
  MetodoPago(nombre: 'Efectivo Bs', icon: Icons.payments, moneda: Moneda.bs),
  MetodoPago(nombre: 'Pago Móvil', icon: Icons.smartphone, moneda: Moneda.bs),
  MetodoPago(nombre: 'Zelle', icon: Icons.account_balance, moneda: Moneda.usd),
  MetodoPago(nombre: 'Transferencia', icon: Icons.swap_horiz, moneda: Moneda.mix),
  MetodoPago(nombre: 'Punto Débito', icon: Icons.credit_card, moneda: Moneda.usd),
  MetodoPago(nombre: 'Punto Crédito', icon: Icons.credit_card, moneda: Moneda.usd),
  MetodoPago(nombre: 'Binance Pay', icon: Icons.currency_bitcoin, moneda: Moneda.usd),
  MetodoPago(nombre: 'Bio Pago', icon: Icons.fingerprint, moneda: Moneda.bs),
  MetodoPago(nombre: 'Zinli', icon: Icons.account_balance_wallet, moneda: Moneda.usd),
  MetodoPago(nombre: 'Bybit Pay', icon: Icons.currency_bitcoin, moneda: Moneda.usd),
  MetodoPago(nombre: 'Fiado', icon: Icons.handshake, moneda: Moneda.mix),
];

String monedaLabel(Moneda m) {
  switch (m) {
    case Moneda.usd:
      return 'USD';
    case Moneda.bs:
      return 'Bs';
    case Moneda.mix:
      return 'MIX';
  }
}
