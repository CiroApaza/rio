// INICIO: archivo codigos_reservados.dart
// Lista fija de codigos de producto que las calculadoras del home usan
// como referencia (baldosas, panel pvc, drywall, etc.). Si el distribuidor
// edita uno de estos codigos, los calculos pueden romperse — por eso
// el editor de productos muestra una advertencia en rojo cuando el
// usuario abre o crea uno con codigo reservado.
//
// Mantener sincronizado con los calculadores en lib/screens/<modulo>/.

// INICIO: lista oficial de codigos reservados
const Set<String> kCodigosReservadosCalculadoras = <String>{
  'CI014', // baldosa principal
  'CI016', // baldosa secundaria
  'CI032', // panel pvc 4.25m
  'CI033', // panel pvc 5.95m
  'CI034', // piso laminado
  'CI035', // cielo razo
  'CI036', // drywall
  'CI037', // lamina bambu
  'CI039', // marmol / wall panel
};
// FIN: lista oficial de codigos reservados

// INICIO: helper esCodigoReservado
bool esCodigoReservado(String? codigo) {
  if (codigo == null) return false;
  return kCodigosReservadosCalculadoras.contains(codigo.trim().toUpperCase());
}
// FIN: helper esCodigoReservado
// FIN: archivo codigos_reservados.dart
