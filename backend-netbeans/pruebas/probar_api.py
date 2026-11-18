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


PASTOR = "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01"


class Productos(unittest.TestCase):

    def test_lista_activos_ordenados(self):
        estado, cuerpo = get("/api/products")
        self.assertEqual(estado, 200)
        self.assertEqual([p["name"] for p in cuerpo], ["Bistec", "Pastor", "Suadero"])
        self.assertEqual([p["priceCents"] for p in cuerpo], [2200, 1800, 2000])
        self.assertTrue(all(p["isActive"] is True for p in cuerpo))

    def test_detalle_por_id(self):
        estado, cuerpo = get("/api/products/" + PASTOR)
        self.assertEqual(estado, 200)
        self.assertEqual(cuerpo["name"], "Pastor")
        self.assertEqual(cuerpo["priceCents"], 1800)

    def test_detalle_inexistente_404(self):
        estado, cuerpo = get("/api/products/" + nuevo_id())
        self.assertEqual(estado, 404)
        self.assertIn("error", cuerpo)

    def test_detalle_id_invalido_400(self):
        estado, cuerpo = get("/api/products/abc")
        self.assertEqual(estado, 400)
        self.assertIn("error", cuerpo)


if __name__ == "__main__":
    BASE_URL = sys.argv[1].rstrip("/")
    unittest.main(argv=[sys.argv[0]] + sys.argv[2:])
