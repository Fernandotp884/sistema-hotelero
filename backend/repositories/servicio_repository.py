from database.connection import get_connection
from models.servicio import Servicio

class ServicioRepository:
    def get_all(self):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM servicios ORDER BY nombre")
        rows = cur.fetchall(); conn.close()
        return [Servicio.from_row(r) for r in rows]
    def get_by_id(self, id):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM servicios WHERE id=%s", (id,))
        row = cur.fetchone(); conn.close()
        return Servicio.from_row(row) if row else None
    def create(self, s: Servicio):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("INSERT INTO servicios (nombre,precio_base,es_por_noche,categoria,icono) VALUES (%s,%s,%s,%s,%s)",
                    (s.nombre, s.precio_base, s.es_por_noche, s.categoria, s.icono))
        conn.commit(); s.id = cur.lastrowid; conn.close(); return s
    def update(self, s: Servicio):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("UPDATE servicios SET nombre=%s,precio_base=%s,es_por_noche=%s,categoria=%s,icono=%s WHERE id=%s",
                    (s.nombre, s.precio_base, s.es_por_noche, s.categoria, s.icono, s.id))
        conn.commit(); conn.close()
    def delete(self, id):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("DELETE FROM servicios WHERE id=%s", (id,))
        conn.commit(); conn.close()