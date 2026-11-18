# Uso: python pruebas/probar_api.py BASE_URL [args de unittest]
import json
import sys
import time
import unittest
import urllib.error
import urllib.request
import uuid
from datetime import datetime
from zoneinfo import ZoneInfo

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
        estado, cuerpo = get("/api/products/" + PASTOR.upper())
        self.assertEqual(estado, 200)
        self.assertEqual(cuerpo["name"], "Pastor")

    def test_detalle_inexistente_404(self):
        estado, cuerpo = get("/api/products/" + nuevo_id())
        self.assertEqual(estado, 404)
        self.assertIn("error", cuerpo)

    def test_detalle_id_invalido_400(self):
        estado, cuerpo = get("/api/products/abc")
        self.assertEqual(estado, 400)
        self.assertIn("error", cuerpo)
        estado, cuerpo = get("/api/products/1-2-3-4-5")
        self.assertEqual(estado, 400)
        self.assertIn("error", cuerpo)


BISTEC = "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02"
CLIENTE = "Prueba automática"


def cuerpo(id_pedido, cliente, articulos):
    return {"id": id_pedido, "customerName": cliente,
            "items": [{"productId": p, "quantity": c} for p, c in articulos]}


class Pedidos(unittest.TestCase):

    def crear(self, datos):
        estado, pedido = post("/api/orders", datos)
        self.assertEqual(estado, 201, pedido)
        return pedido

    def ids(self, ruta):
        estado, lista = get(ruta)
        self.assertEqual(estado, 200, lista)
        return [p["id"] for p in lista]

    def test_crear_calcula_total_en_servidor(self):
        datos = cuerpo(nuevo_id(), CLIENTE + " Mesa 3", [(PASTOR, 2), (BISTEC, 1)])
        datos["totalCents"] = 1
        pedido = self.crear(datos)
        self.assertEqual(pedido["totalCents"], 5800)
        self.assertEqual(pedido["status"], "pending")
        self.assertIsNone(pedido["deliveredAt"])
        self.assertRegex(pedido["createdAt"], r"^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d[+-]\d\d:\d\d$")
        lineas = [(a["productName"], a["lineTotalCents"]) for a in pedido["items"]]
        self.assertEqual(lineas, [("Bistec", 2200), ("Pastor", 3600)])

    def test_reintento_mismo_id_devuelve_el_mismo(self):
        datos = cuerpo(nuevo_id(), CLIENTE + " reintento", [(PASTOR, 1)])
        primero = self.crear(datos)
        estado, segundo = post("/api/orders", datos)
        self.assertEqual(estado, 200, segundo)
        self.assertEqual(segundo["totalCents"], primero["totalCents"])
        self.assertEqual(segundo["createdAt"], primero["createdAt"])
        self.assertEqual(self.ids("/api/orders").count(datos["id"]), 1)

    def test_reintento_con_uuid_en_mayusculas(self):
        id_pedido = nuevo_id()
        datos = cuerpo(id_pedido.upper(), CLIENTE + " mayúsculas", [(PASTOR.upper(), 1)])
        pedido = self.crear(datos)
        self.assertEqual(pedido["id"], id_pedido.lower())
        self.assertEqual(post("/api/orders", datos)[0], 200)
        self.assertEqual(get("/api/orders/" + id_pedido.lower())[0], 200)

    def test_mismo_id_contenido_distinto_409(self):
        id_pedido = nuevo_id()
        self.crear(cuerpo(id_pedido, CLIENTE + " 409", [(PASTOR, 1)]))
        estado, respuesta = post("/api/orders", cuerpo(id_pedido, CLIENTE + " 409", [(PASTOR, 2)]))
        self.assertEqual(estado, 409, respuesta)
        self.assertIn("error", respuesta)

    def test_consultar_por_id_y_lista_filtrada(self):
        pedido = self.crear(cuerpo(nuevo_id(), CLIENTE + " consulta", [(PASTOR, 1), (BISTEC, 2)]))
        estado, leido = get("/api/orders/" + pedido["id"])
        self.assertEqual(estado, 200, leido)
        self.assertEqual(leido, pedido)
        self.assertEqual(len(leido["items"]), 2)
        self.assertIn(pedido["id"], self.ids("/api/orders?status=pending"))
        self.assertNotIn(pedido["id"], self.ids("/api/orders?status=delivered"))
        estado, respuesta = get("/api/orders?status=otro")
        self.assertEqual(estado, 400)
        self.assertIn("error", respuesta)

    def test_consultar_inexistente_404_e_id_invalido_400(self):
        estado, respuesta = get("/api/orders/" + nuevo_id())
        self.assertEqual(estado, 404)
        self.assertIn("error", respuesta)
        for malo in ["abc", "1-2-3-4-5"]:
            estado, respuesta = get("/api/orders/" + malo)
            self.assertEqual(estado, 400)
            self.assertIn("error", respuesta)

    def test_validaciones_400(self):
        casos = [
            cuerpo(nuevo_id(), CLIENTE, []),
            cuerpo(nuevo_id(), CLIENTE, [(PASTOR, 0)]),
            cuerpo(nuevo_id(), CLIENTE, [(PASTOR, 100)]),
            cuerpo(nuevo_id(), CLIENTE, [(PASTOR, 1), (PASTOR.upper(), 2)]),
            cuerpo(nuevo_id(), CLIENTE, [(nuevo_id(), 1)]),
            cuerpo(nuevo_id(), CLIENTE.ljust(61, "x"), [(PASTOR, 1)]),
            cuerpo(nuevo_id(), CLIENTE + " \u0000", [(PASTOR, 1)]),
            cuerpo("abc", CLIENTE, [(PASTOR, 1)]),
        ]
        for datos in casos:
            with self.subTest(datos=datos):
                estado, respuesta = post("/api/orders", datos)
                self.assertEqual(estado, 400, respuesta)
                self.assertIn("error", respuesta)

    def test_cliente_vacio_es_null(self):
        # Sin nombre no se puede borrar por nombre; este prefijo de id lo marca como de prueba
        id_pedido = "00000000-0000-4000-8000-" + uuid.uuid4().hex[:12]
        pedido = self.crear(cuerpo(id_pedido, "   ", [(PASTOR, 1)]))
        self.assertIsNone(pedido["customerName"])

    def test_cliente_con_acentos_y_emoji(self):
        nombre = CLIENTE + " Doña Lupe 🌮"
        datos = cuerpo(nuevo_id(), nombre, [(PASTOR, 1)])
        self.assertEqual(self.crear(datos)["customerName"], nombre)
        self.assertEqual(get("/api/orders/" + datos["id"])[1]["customerName"], nombre)
        self.assertEqual(post("/api/orders", datos)[0], 200)

    def test_cuerpos_raros_dan_400(self):
        def con(**cambios):
            datos = cuerpo(nuevo_id(), CLIENTE, [(PASTOR, 1)])
            datos.update(cambios)
            return json.dumps(datos)

        raros = [
            "", "null", "{",
            con(items=[{"productId": PASTOR, "quantity": 2.5}]),
            con(items=[{"productId": PASTOR, "quantity": "dos"}]),
            con(items={}),
        ]
        for texto in raros:
            with self.subTest(cuerpo=texto):
                estado, respuesta = post("/api/orders", texto)
                self.assertEqual(estado, 400, respuesta)
                self.assertIn("error", respuesta)

    def test_tipo_de_contenido_incorrecto_415(self):
        estado, respuesta = post("/api/orders", cuerpo(nuevo_id(), CLIENTE, [(PASTOR, 1)]), tipo="text/plain")
        self.assertEqual(estado, 415)
        self.assertIn("error", respuesta)


class EstadoYVentas(unittest.TestCase):

    def setUp(self):
        self.v0 = self.ventas()

    def ventas(self):
        estado, ventas = get("/api/sales/today")
        self.assertEqual(estado, 200, ventas)
        return ventas

    def crear(self, cliente):
        estado, pedido = post("/api/orders", cuerpo(nuevo_id(), CLIENTE + " " + cliente, [(PASTOR, 2), (BISTEC, 1)]))
        self.assertEqual(estado, 201, pedido)
        self.assertEqual(pedido["totalCents"], 5800)
        return pedido

    def cambiar(self, id_pedido, status):
        estado, pedido = patch("/api/orders/" + id_pedido + "/status", {"status": status})
        self.assertEqual(estado, 200, pedido)
        self.assertEqual(pedido["status"], status)
        return pedido

    def assertVentas(self, pedidos, total):
        ventas = self.ventas()
        self.assertEqual(ventas["deliveredOrders"], self.v0["deliveredOrders"] + pedidos)
        self.assertEqual(ventas["totalCents"], self.v0["totalCents"] + total)

    def test_entregar_suma_a_ventas_una_sola_vez(self):
        pedido = self.crear("entregar")
        entregado = self.cambiar(pedido["id"], "delivered")
        self.assertIsNotNone(entregado["deliveredAt"])
        self.assertVentas(1, 5800)
        # deliveredAt va sin fracciones; sin esperar, un delivered_at reescrito se vería igual
        time.sleep(1.1)
        otra_vez = self.cambiar(pedido["id"], "delivered")
        self.assertEqual(otra_vez["deliveredAt"], entregado["deliveredAt"])
        self.assertVentas(1, 5800)

    def test_regresar_a_pendiente_lo_saca_de_ventas(self):
        pedido = self.crear("regresar")
        self.cambiar(pedido["id"], "delivered")
        regresado = self.cambiar(pedido["id"], "pending")
        self.assertIsNone(regresado["deliveredAt"])
        self.assertVentas(0, 0)

    def test_ventas_formato(self):
        hoy = datetime.now(ZoneInfo("America/Mexico_City")).date().isoformat()
        self.assertEqual(self.v0["date"], hoy)
        self.assertEqual(self.v0["timeZone"], "America/Mexico_City")

    def test_estado_invalido_400_y_pedido_inexistente_404(self):
        ruta = "/api/orders/" + self.crear("estado inválido")["id"] + "/status"
        for datos in [{"status": "listo"}, {}, {"status": "Delivered"}, {"status": ["delivered"]}, "", "null", "{", "[]"]:
            with self.subTest(cuerpo=datos):
                estado, respuesta = patch(ruta, datos)
                self.assertEqual(estado, 400, respuesta)
                self.assertEqual(respuesta, {"error": "status debe ser pending o delivered"})
        estado, respuesta = patch("/api/orders/abc/status", {"status": "delivered"})
        self.assertEqual(estado, 400, respuesta)
        self.assertIn("error", respuesta)
        estado, respuesta = patch("/api/orders/" + nuevo_id() + "/status", {"status": "delivered"})
        self.assertEqual(estado, 404, respuesta)
        self.assertIn("error", respuesta)


if __name__ == "__main__":
    BASE_URL = sys.argv[1].rstrip("/")
    unittest.main(argv=[sys.argv[0]] + sys.argv[2:])
