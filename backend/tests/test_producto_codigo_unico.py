import asyncio
from types import SimpleNamespace
from unittest.mock import AsyncMock, MagicMock

import pytest
from fastapi import HTTPException

from app.routers.productos import _validar_codigos_libres


def db_con(fila):
    resultado = MagicMock()
    resultado.first.return_value = fila
    db = MagicMock()
    db.execute = AsyncMock(return_value=resultado)
    return db


def test_codigo_repetido_con_otras_mayusculas_se_rechaza():
    db = db_con(SimpleNamespace(nombre="Igora Royal 6-0", activo=True))
    with pytest.raises(HTTPException) as error:
        asyncio.run(_validar_codigos_libres(db, "igr-60", None))
    assert error.value.status_code == 400
    assert "Igora Royal 6-0" in error.value.detail
    # la consulta compara en minusculas
    consulta = str(db.execute.call_args.args[0])
    assert "lower" in consulta


def test_codigo_de_producto_dado_de_baja_lo_avisa():
    db = db_con(SimpleNamespace(nombre="Viejo", activo=False))
    with pytest.raises(HTTPException) as error:
        asyncio.run(_validar_codigos_libres(db, None, "7790001"))
    assert "dado de baja" in error.value.detail
    assert "código de barras" in error.value.detail


def test_codigo_libre_o_vacio_pasa():
    db = db_con(None)
    asyncio.run(_validar_codigos_libres(db, "NUEVO-1", "  ", excluir_id=3))
    # el codigo de barras vacio no se consulta
    assert db.execute.await_count == 1
    assert "producto.id !=" in str(db.execute.call_args.args[0])
