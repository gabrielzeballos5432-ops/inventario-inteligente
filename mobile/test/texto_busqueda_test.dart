import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_app/core/utils/texto_busqueda.dart';

void main() {
  test('no distingue tildes, ñ ni mayúsculas', () {
    expect(paraBuscar('  Peróxido  UÑAS '), 'peroxido unas');
    expect(coincideBusqueda('peroxido', ['Peróxido Igora 20 vol 1 L']), isTrue);
    expect(coincideBusqueda('UNAS', ['Lima de uñas 180/240']), isTrue);
  });

  test('cada palabra puede estar en cualquier parte y en cualquier campo', () {
    expect(coincideBusqueda('peroxido 30', ['Peróxido Igora 30 vol 1 L']), isTrue);
    expect(coincideBusqueda('igora per-i30', ['Peróxido Igora 30', 'PER-I30']), isTrue);
    expect(coincideBusqueda('peroxido 99', ['Peróxido Igora 30 vol 1 L']), isFalse);
  });

  test('consulta vacía coincide y campos nulos se ignoran', () {
    expect(coincideBusqueda('  ', [null]), isTrue);
    expect(coincideBusqueda('abc', [null, null]), isFalse);
  });
}
