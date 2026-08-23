/// Formato dual USD/Bs, usado en el calculador de Presupuesto (que sí
/// necesita mostrar el equivalente en bolívares del total sugerido).
String formatMoney(double n) {
  final fixed = n.toStringAsFixed(2);
  final parts = fixed.split('.');
  final intPart = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => ',',
  );
  return '\$ $intPart.${parts[1]}';
}

String formatBs(double n, double tasaCambio) => formatMoney(n * tasaCambio).replaceFirst('\$', 'Bs.');
