"""
Firestore con la forma de uso de pymongo (demo en GCP con las bases antiguas).

    from app.core.fsdb import db, new_id
    db["Chat_nr"].find_one({"_id": id_chat})
    db["nivel_usuario"].update_one({"uid": uid, "tema": tema}, {"$inc": {...}}, upsert=True)

Colecciones: Chat_nr, Hilo_chat, Contexto_chat, Perfil_usuario (como siempre) y
nivel_usuario, que vive en Perfil_usuario/{uid}/nivel_usuario/{tema} ("/" del tema → "_").
Operadores soportados: igualdad en filtros; $set, $inc, $push y $addToSet en actualizaciones.
"""
from __future__ import annotations

import copy
import secrets
import threading
from datetime import datetime, timezone
from typing import Any, Callable

NIVEL = "nivel_usuario"


# ── Valores ──────────────────────────────────────────────────────────────────
def desde_store(v: Any) -> Any:
    """Fechas de Firestore → datetime sin zona (UTC), como devolvía pymongo."""
    if isinstance(v, datetime):
        return v.astimezone(timezone.utc).replace(tzinfo=None) if v.tzinfo else v
    if hasattr(v, "to_datetime"):
        return desde_store(v.to_datetime())
    if isinstance(v, list):
        return [desde_store(x) for x in v]
    if isinstance(v, dict):
        return {k: desde_store(x) for k, x in v.items()}
    return v


def _validar(v: Any, dentro_de_arreglo: bool = False) -> None:
    if isinstance(v, list):
        if dentro_de_arreglo:
            raise ValueError("Firestore: arreglo dentro de arreglo")
        for x in v:
            _validar(x, True)
    elif isinstance(v, dict):
        for x in v.values():
            _validar(x, False)


def _leer(doc: dict, campo: str) -> Any:
    o: Any = doc
    for k in campo.split("."):
        o = o.get(k) if isinstance(o, dict) else None
    return o


def _escribir(doc: dict, campo: str, valor: Any) -> None:
    partes = campo.split(".")
    o = doc
    for p in partes[:-1]:
        if not isinstance(o.get(p), dict):
            o[p] = {}
        o = o[p]
    o[partes[-1]] = valor


def coincide(doc: dict, filtro: dict) -> bool:
    return all(_leer(doc, k) == v for k, v in filtro.items())


def aplicar_update(doc: dict, upd: dict) -> dict:
    r = copy.deepcopy(doc)
    for op, campos in upd.items():
        for campo, valor in campos.items():
            actual = _leer(r, campo)
            if op == "$set":
                _escribir(r, campo, valor)
            elif op == "$inc":
                _escribir(r, campo, (actual or 0) + valor)
            elif op in ("$push", "$addToSet"):
                nuevos = valor["$each"] if isinstance(valor, dict) and "$each" in valor else [valor]
                lista = list(actual) if isinstance(actual, list) else []
                for x in nuevos:
                    if op == "$push" or x not in lista:
                        lista.append(x)
                _escribir(r, campo, lista)
            else:
                raise ValueError(f"Operador no soportado en Firestore: {op}")
    return r


def id_tema(tema: str) -> str:
    return str(tema).replace("/", "_")


def new_id() -> str:
    """Id nuevo (hex de 24 caracteres, como los de MongoDB)."""
    return secrets.token_hex(12)


# ── Drivers ──────────────────────────────────────────────────────────────────
class MemoryDriver:
    """Firestore en memoria para pruebas (valida como Firestore)."""

    def __init__(self) -> None:
        self._docs: dict[str, dict] = {}

    def get(self, path: str) -> dict | None:
        return copy.deepcopy(self._docs.get(path))

    def set(self, path: str, data: dict) -> None:
        _validar(data)
        self._docs[path] = copy.deepcopy(data)

    def delete(self, path: str) -> None:
        self._docs.pop(path, None)

    def list(self, col_path: str, eq: dict) -> list[tuple[str, dict]]:
        n = col_path.count("/") + 2
        return [
            (p, copy.deepcopy(d)) for p, d in self._docs.items()
            if p.startswith(col_path + "/") and p.count("/") + 1 == n and all(d.get(k) == v for k, v in eq.items())
        ]

    def list_group(self, name: str) -> list[tuple[str, dict]]:
        return [(p, copy.deepcopy(d)) for p, d in self._docs.items() if p.split("/")[-2:-1] == [name]]

    def tx(self, fn: Callable[["MemoryDriver"], Any]) -> Any:
        return fn(self)

    # Solo para pruebas
    def datos(self, path: str) -> dict | None:
        return self._docs.get(path)

    def sembrar(self, path: str, data: dict) -> None:
        self._docs[path] = copy.deepcopy(data)


class AdminDriver:
    """Driver real sobre firebase-admin. Con `t` trabaja dentro de una transacción."""

    def __init__(self, client, t=None) -> None:
        self.c = client
        self.t = t

    def get(self, path: str) -> dict | None:
        s = self.c.document(path).get(transaction=self.t)
        return s.to_dict() if s.exists else None

    def set(self, path: str, data: dict) -> None:
        ref = self.c.document(path)
        self.t.set(ref, data) if self.t else ref.set(data)

    def delete(self, path: str) -> None:
        ref = self.c.document(path)
        self.t.delete(ref) if self.t else ref.delete()

    def _consultar(self, q) -> list[tuple[str, dict]]:
        return [(d.reference.path, d.to_dict()) for d in q.stream(transaction=self.t)]

    def list(self, col_path: str, eq: dict) -> list[tuple[str, dict]]:
        from google.cloud.firestore_v1.base_query import FieldFilter
        q = self.c.collection(col_path)
        for k, v in eq.items():
            q = q.where(filter=FieldFilter(k, "==", v))
        return self._consultar(q)

    def list_group(self, name: str) -> list[tuple[str, dict]]:
        return self._consultar(self.c.collection_group(name))

    def tx(self, fn: Callable[["AdminDriver"], Any]) -> Any:
        if self.t is not None:
            return fn(self)
        from google.cloud import firestore as gcf

        @gcf.transactional
        def correr(t):
            return fn(AdminDriver(self.c, t))

        return correr(self.c.transaction())


_driver: Any = None
_lock = threading.Lock()


def usar_driver(d: Any) -> None:
    """Para pruebas: reemplaza el driver (por ejemplo, MemoryDriver())."""
    global _driver
    _driver = d


def _driver_actual():
    global _driver
    if _driver is None:
        with _lock:
            if _driver is None:
                import firebase_admin
                from firebase_admin import credentials, firestore
                from app.core.config import settings

                if not settings.FIREBASE_CREDENTIALS_PATH:
                    raise RuntimeError("Falta FIREBASE_CREDENTIALS_PATH (JSON de la cuenta de servicio de Firebase).")
                if not firebase_admin._apps:
                    firebase_admin.initialize_app(credentials.Certificate(settings.FIREBASE_CREDENTIALS_PATH))
                _driver = AdminDriver(firestore.client())
    return _driver


# ── Colección con forma de pymongo ───────────────────────────────────────────
class FsCollection:
    def __init__(self, nombre: str) -> None:
        self.nombre = nombre

    @property
    def _nivel(self) -> bool:
        return self.nombre == NIVEL

    def _camino(self, doc: dict) -> str:
        if self._nivel:
            return f"Perfil_usuario/{doc['uid']}/{NIVEL}/{id_tema(doc['tema'])}"
        return f"{self.nombre}/{doc['_id']}"

    def _a_doc(self, path: str, data: dict) -> dict:
        data = desde_store(data)
        s = path.split("/")
        if self._nivel:
            return {**data, "uid": data.get("uid") or s[1], "tema": data.get("tema") or s[3], "_id": s[3]}
        return {**data, "_id": s[-1]}

    def _filas(self, filtro: dict, d) -> list[tuple[str, dict]]:
        if self._nivel:
            uid = filtro.get("uid")
            return d.list(f"Perfil_usuario/{uid}/{NIVEL}", {}) if isinstance(uid, str) else d.list_group(NIVEL)
        if isinstance(filtro.get("_id"), str):
            path = f"{self.nombre}/{filtro['_id']}"
            data = d.get(path)
            return [(path, data)] if data is not None else []
        if "_id" in filtro:  # _id presente pero vacío: no coincide con nada (no recorrer la colección)
            return []
        eq = {k: v for k, v in filtro.items() if k != "_id" and "." not in k and not isinstance(v, dict)}
        return d.list(self.nombre, eq)

    def _buscar(self, filtro: dict, d=None) -> list[tuple[str, dict]]:
        d = d or _driver_actual()
        return [(p, doc) for p, doc in ((p, self._a_doc(p, x)) for p, x in self._filas(filtro, d)) if coincide(doc, filtro)]

    @staticmethod
    def _guardable(doc: dict) -> dict:
        return {k: v for k, v in doc.items() if k != "_id"}

    def find_one(self, filtro: dict, proyeccion: dict | None = None) -> dict | None:
        r = self._buscar(filtro)
        return r[0][1] if r else None

    def find(self, filtro: dict | None = None, proyeccion: dict | None = None) -> list[dict]:
        return [doc for _, doc in self._buscar(filtro or {})]

    def insert_one(self, doc: dict) -> None:
        completo = {**doc, "_id": doc.get("_id") or new_id()}
        _driver_actual().set(self._camino(completo), self._guardable(completo))

    def update_one(self, filtro: dict, upd: dict, upsert: bool = False) -> int:
        def hacer(t):
            r = self._buscar(filtro, t)
            if r:
                path, doc = r[0]
                t.set(path, self._guardable(aplicar_update(doc, upd)))
                return 1
            if upsert:
                base = {k: v for k, v in filtro.items() if "." not in k and not isinstance(v, dict)}
                base.setdefault("_id", new_id())
                nuevo = aplicar_update(base, upd)
                t.set(self._camino(nuevo), self._guardable(nuevo))
            return 0

        return _driver_actual().tx(hacer)

    def delete_one(self, filtro: dict) -> None:
        r = self._buscar(filtro)
        if r:
            _driver_actual().delete(r[0][0])

    def delete_many(self, filtro: dict) -> None:
        for path, _ in self._buscar(filtro):
            _driver_actual().delete(path)


class _Db:
    def __getitem__(self, nombre: str) -> FsCollection:
        return FsCollection(nombre)


db = _Db()
