/// Normaliza un texto para buscar: minúsculas, sin tildes ni diéresis y sin
/// espacios repetidos. Quien busca escribe "peroxido" o "unas" sin acento;
/// con `toLowerCase().contains` a secas esas búsquedas no encontraban
/// "Peróxido" ni "Uñas".
String paraBuscar(String texto) {
  final minusculas = texto.toLowerCase().trim();
  final buffer = StringBuffer();
  var espacioPrevio = false;
  for (final rune in minusculas.runes) {
    final caracter = String.fromCharCode(rune);
    if (caracter.trim().isEmpty) {
      if (!espacioPrevio) buffer.write(' ');
      espacioPrevio = true;
      continue;
    }
    espacioPrevio = false;
    buffer.write(_sinTilde[caracter] ?? caracter);
  }
  return buffer.toString();
}

/// Verdadero si cada palabra de `consulta` aparece en alguno de los `campos`,
/// sin distinguir mayúsculas ni tildes ni el orden de las palabras:
/// "peroxido 30" encuentra "Peróxido Igora 30 vol 1 L". Una consulta vacía
/// coincide con todo.
bool coincideBusqueda(String consulta, Iterable<String?> campos) {
  final buscada = paraBuscar(consulta);
  if (buscada.isEmpty) return true;
  final texto = campos.whereType<String>().map(paraBuscar).join(' ');
  return buscada.split(' ').every(texto.contains);
}

const _sinTilde = {
  'á': 'a', 'à': 'a', 'ä': 'a', 'â': 'a',
  'é': 'e', 'è': 'e', 'ë': 'e', 'ê': 'e',
  'í': 'i', 'ì': 'i', 'ï': 'i', 'î': 'i',
  'ó': 'o', 'ò': 'o', 'ö': 'o', 'ô': 'o',
  'ú': 'u', 'ù': 'u', 'ü': 'u', 'û': 'u',
  'ñ': 'n',
};
