from database.connection import get_connection
from models.sucursal import Sucursal

class SucursalRepository:
    def get_all(self):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM sucursales ORDER BY nombre")
        rows = cur.fetchall(); conn.close()
        return [Sucursal.from_row(r) for r in rows]
    def get_by_id(self, id):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM sucursales WHERE id=%s", (id,))
        row = cur.fetchone(); conn.close()
        return Sucursal.from_row(row) if row else None
    def create(self, s: Sucursal):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("INSERT INTO sucursales (hotel_id,nombre,ciudad,telefono) VALUES (%s,%s,%s,%s)",
                    (s.hotel_id, s.nombre, s.ciudad, s.telefono))
        conn.commit(); s.id = cur.lastrowid; conn.close(); return s
    def update(self, s: Sucursal):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("UPDATE sucursales SET hotel_id=%s,nombre=%s,ciudad=%s,telefono=%s WHERE id=%s",
                    (s.hotel_id, s.nombre, s.ciudad, s.telefono, s.id))
        conn.commit(); conn.close()
    def delete(self, id):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("DELETE FROM sucursales WHERE id=%s", (id,))
        conn.commit(); conn.close()