from database.connection import get_connection
from models.reserva import Reserva
from models.habitacion import Habitacion
from models.consumo import Consumo
from models.servicio import Servicio
from models.pago import Pago

class ReservaRepository:
    def _row_to_reserva(self, row):
        hab = Habitacion.from_row({'id': row['habitacion_id'], 'sucursal_id': row['hab_sucursal_id'],
            'numero': row['hab_numero'], 'tipo': row['hab_tipo'],
            'tarifa_base': row['hab_tarifa'], 'estado': row['hab_estado'],
            'tiene_jacuzzi': row['hab_jacuzzi']})
        return Reserva(id=row['id'], cliente_id=row['cliente_id'], habitacion=hab,
                       fecha_inicio=row['fecha_inicio'], fecha_fin=row['fecha_fin'],
                       estado=row['estado'], notas=row['notas'])
    def _load_relaciones(self, reserva):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("""SELECT c.*, s.nombre AS serv_nombre, s.precio_base AS serv_precio,
                       s.es_por_noche AS serv_por_noche, s.categoria AS serv_cat, s.icono AS serv_icono
                       FROM consumos c JOIN servicios s ON c.servicio_id = s.id WHERE c.reserva_id=%s""", (reserva.id,))
        for r in cur.fetchall():
            serv = Servicio.from_row({'id': r['servicio_id'], 'nombre': r['serv_nombre'],
                'precio_base': r['serv_precio'], 'es_por_noche': r['serv_por_noche'],
                'categoria': r['serv_cat'], 'icono': r['serv_icono']})
            reserva.consumos.append(Consumo(id=r['id'], reserva_id=r['reserva_id'], servicio=serv,
                                            cantidad=r['cantidad'], fecha=r['fecha'],
                                            noches_estadia=reserva.noches()))
        cur.execute("SELECT * FROM pagos WHERE reserva_id=%s", (reserva.id,))
        reserva.pagos = [Pago.from_row(r) for r in cur.fetchall()]
        conn.close()
    def get_all(self):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("""SELECT r.*, h.sucursal_id AS hab_sucursal_id, h.numero AS hab_numero,
                       h.tipo AS hab_tipo, h.tarifa_base AS hab_tarifa, h.estado AS hab_estado,
                       h.tiene_jacuzzi AS hab_jacuzzi
                       FROM reservas r JOIN habitaciones h ON r.habitacion_id = h.id
                       ORDER BY r.fecha_inicio DESC""")
        rows = cur.fetchall(); conn.close()
        reservas = [self._row_to_reserva(r) for r in rows]
        for res in reservas: self._load_relaciones(res)
        return reservas
    def get_by_id(self, id):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("""SELECT r.*, h.sucursal_id AS hab_sucursal_id, h.numero AS hab_numero,
                       h.tipo AS hab_tipo, h.tarifa_base AS hab_tarifa, h.estado AS hab_estado,
                       h.tiene_jacuzzi AS hab_jacuzzi
                       FROM reservas r JOIN habitaciones h ON r.habitacion_id = h.id WHERE r.id=%s""", (id,))
        row = cur.fetchone(); conn.close()
        if not row: return None
        res = self._row_to_reserva(row); self._load_relaciones(res); return res
    def create(self, r: Reserva):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("INSERT INTO reservas (cliente_id,habitacion_id,fecha_inicio,fecha_fin,estado,notas) VALUES (%s,%s,%s,%s,%s,%s)",
                    (r.cliente_id, r.habitacion.id, r.fecha_inicio, r.fecha_fin, r._estado, r.notas))
        conn.commit(); r.id = cur.lastrowid; conn.close(); return r
    def update(self, r: Reserva):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("UPDATE reservas SET cliente_id=%s,habitacion_id=%s,fecha_inicio=%s,fecha_fin=%s,estado=%s,notas=%s WHERE id=%s",
                    (r.cliente_id, r.habitacion.id, r.fecha_inicio, r.fecha_fin, r._estado, r.notas, r.id))
        conn.commit(); conn.close()
    def delete(self, id):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("DELETE FROM reservas WHERE id=%s", (id,))
        conn.commit(); conn.close()