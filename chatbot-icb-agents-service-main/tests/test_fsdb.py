"""Pruebas del adaptador Firestore con forma de pymongo (demo en GCP)."""
from datetime import datetime

import pytest

from app.core import fsdb
from app.core.fsdb import MemoryDriver, db, new_id, usar_driver


@pytest.fixture
def mem():
    d = MemoryDriver()
    usar_driver(d)
    return d


def test_insert_y_find_one(mem):
    db["Chat_nr"].insert_one({"_id": "c1", "uid": "u1"})
    assert db["Chat_nr"].find_one({"_id": "c1"}) == {"_id": "c1", "uid": "u1"}
    assert mem.datos("Chat_nr/c1") == {"uid": "u1"}
    assert db["Chat_nr"].find_one({"_id": "no"}) is None


def test_find_one_con_proyeccion_devuelve_el_documento(mem):
    db["Chat_nr"].insert_one({"_id": "c1", "id_tail": "h9", "otro": 1})
    assert db["Chat_nr"].find_one({"_id": "c1"}, {"id_tail": 1})["id_tail"] == "h9"


def test_update_one_upsert_con_set_e_inc(mem):
    for _ in range(2):
        db["Chat_nr"].update_one({"_id": "c1"}, {"$set": {"a": 1}, "$inc": {"total_hilos": 1}}, upsert=True)
    assert db["Chat_nr"].find_one({"_id": "c1"}) == {"_id": "c1", "a": 1, "total_hilos": 2}


def test_update_one_sin_upsert_no_crea(mem):
    assert db["Chat_nr"].update_one({"_id": "no"}, {"$set": {"a": 1}}) == 0
    assert db["Chat_nr"].find_one({"_id": "no"}) is None


def test_add_to_set_no_repite(mem):
    for v in ["x", "y", "x"]:
        db["Chat_nr"].update_one({"_id": "c1"}, {"$addToSet": {"resumenes": v}}, upsert=True)
    assert db["Chat_nr"].find_one({"_id": "c1"})["resumenes"] == ["x", "y"]


def test_operador_desconocido_falla(mem):
    db["X"].insert_one({"_id": "a"})
    with pytest.raises(ValueError, match=r"\$rename"):
        db["X"].update_one({"_id": "a"}, {"$rename": {"a": "b"}})


def test_nivel_usuario_vive_en_el_perfil(mem):
    db["nivel_usuario"].update_one(
        {"uid": "u1", "tema": "Límites/continuidad"}, {"$inc": {"vof_aciertos": 1}}, upsert=True
    )
    assert mem.datos("Perfil_usuario/u1/nivel_usuario/Límites_continuidad") == {
        "uid": "u1", "tema": "Límites/continuidad", "vof_aciertos": 1,
    }
    docs = db["nivel_usuario"].find({"uid": "u1"})
    assert len(docs) == 1 and docs[0]["tema"] == "Límites/continuidad"


def test_nivel_usuario_antiguo_sin_campos(mem):
    mem.sembrar("Perfil_usuario/u2/nivel_usuario/Derivadas", {"vof_errores": 2})
    docs = list(db["nivel_usuario"].find({"uid": "u2"}))
    assert docs[0]["uid"] == "u2" and docs[0]["tema"] == "Derivadas" and docs[0]["vof_errores"] == 2
    db["nivel_usuario"].update_one({"uid": "u2", "tema": "Derivadas"}, {"$set": {"nivel": "bajo"}})
    assert mem.datos("Perfil_usuario/u2/nivel_usuario/Derivadas")["nivel"] == "bajo"


def test_fechas_y_delete(mem):
    ahora = datetime(2026, 12, 1, 12, 0)
    db["Hilo_chat"].insert_one({"_id": "h1", "id_chat_nr": "c1", "created_at": ahora})
    assert db["Hilo_chat"].find_one({"_id": "h1"})["created_at"] == ahora
    assert [d["_id"] for d in db["Hilo_chat"].find({"id_chat_nr": "c1"})] == ["h1"]
    db["Hilo_chat"].delete_many({"id_chat_nr": "c1"})
    assert db["Hilo_chat"].find_one({"_id": "h1"}) is None


def test_arreglo_dentro_de_arreglo_falla(mem):
    with pytest.raises(ValueError, match="arreglo dentro de arreglo"):
        db["X"].insert_one({"_id": "a", "m": [[1]]})


def test_new_id():
    a = new_id()
    assert len(a) == 24 and int(a, 16) >= 0 and a != new_id()


def test_timestamp_de_firestore_sale_como_datetime():
    class Ts:  # lo que devuelve Firestore para fechas tiene to_datetime / es datetime
        def __init__(self, d): self.d = d
        def to_datetime(self): return self.d
    d = datetime(2026, 1, 2)
    assert fsdb.desde_store({"a": Ts(d), "b": [Ts(d)]}) == {"a": d, "b": [d]}


def test_id_vacio_no_recorre_la_coleccion(mem):
    db["Hilo_chat"].insert_one({"_id": "h1", "id_chat_nr": "c1"})
    llamadas = []
    original = mem.list
    mem.list = lambda *a: llamadas.append(a) or original(*a)
    assert db["Hilo_chat"].find_one({"_id": None}) is None
    assert db["Hilo_chat"].update_one({"_id": None}, {"$set": {"a": 1}}) == 0
    assert llamadas == []
