# Uso: python pruebas/probar_api.py BASE_URL [args de unittest]
import json
import sys
import unittest
import urllib.error
import urllib.request
import uuid

BASE_URL = ""


def pedir(metodo, ruta, cuerpo=None, tipo="application/json"):
    datos = None
    encabezados = {}
    if cuerpo is not None:
        texto = cuerpo if isinstance(cuerpo, str) else json.dumps(cuerpo, ensure_ascii=False)
        datos = texto.encode("utf-8")
        encabezados["Content-Type"] = tipo
    req = urllib.request.Request(BASE_URL + ruta, data=datos, headers=encabezados, method=metodo)
    try:
        with urllib.request.urlopen(req, timeout=15) as r:
            estado, texto = r.status, r.read().decode("utf-8")
    except urllib.error.HTTPError as e:
        estado, texto = e.code, e.read().decode("utf-8")
    try:
        return estado, json.loads(texto)
    except ValueError:
        return estado, texto


def get(ruta):
    return pedir("GET", ruta)


def post(ruta, cuerpo, tipo="application/json"):
    return pedir("POST", ruta, cuerpo, tipo)


def patch(ruta, cuerpo):
    return pedir("PATCH", ruta, cuerpo)


def nuevo_id():
    return str(uuid.uuid4())


class Health(unittest.TestCase):

    def test_health_ok(self):
        self.assertEqual(get("/health"), (200, {"status": "ok", "database": "ok"}))

    def test_ruta_inexistente_da_404_json(self):
        estado, cuerpo = get("/api/nada")
        self.assertEqual(estado, 404)
        self.assertIsInstance(cuerpo, dict)
        self.assertIn("error", cuerpo)


if __name__ == "__main__":
    BASE_URL = sys.argv[1].rstrip("/")
    unittest.main(argv=[sys.argv[0]] + sys.argv[2:])
