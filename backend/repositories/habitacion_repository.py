from database.connection import get_connection
from models.habitacion import Habitacion

class HabitacionRepository:
    def get_all(self):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM habitaciones ORDER BY numero")
        rows = cur.fetchall(); conn.close()
        return [Habitacion.from_row(r) for r in rows]
    def get_by_id(self, id):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM habitaciones WHERE id=%s", (id,))
        row = cur.fetchone(); conn.close()
        return Habitacion.from_row(row) if row else None
    def create(self, h: Habitacion):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("INSERT INTO habitaciones (sucursal_id,numero,tipo,tarifa_base,estado,tiene_jacuzzi) VALUES (%s,%s,%s,%s,%s,%s)",
                    (h.sucursal_id, h.numero, h.tipo, h.tarifa_base, h.estado, h.tiene_jacuzzi))
        conn.commit(); h.id = cur.lastrowid; conn.close(); return h
    def update(self, h: Habitacion):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("UPDATE habitaciones SET sucursal_id=%s,numero=%s,tipo=%s,tarifa_base=%s,estado=%s,tiene_jacuzzi=%s WHERE id=%s",
                    (h.sucursal_id, h.numero, h.tipo, h.tarifa_base, h.estado, h.tiene_jacuzzi, h.id))
        conn.commit(); conn.close()
    def delete(self, id):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("DELETE FROM habitaciones WHERE id=%s", (id,))
        conn.commit(); conn.close()