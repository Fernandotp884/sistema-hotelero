from database.connection import get_connection
from models.bitacora import BitacoraActividad


class BitacoraRepository:
    def get_all(self):
        conn = get_connection()
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM bitacora_actividad ORDER BY id DESC")
        rows = cur.fetchall()
        conn.close()
        return [BitacoraActividad.from_row(r) for r in rows]

    def get_by_id(self, id):
        conn = get_connection()
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM bitacora_actividad WHERE id=%s", (id,))
        row = cur.fetchone()
        conn.close()
        return BitacoraActividad.from_row(row) if row else None

    def create(self, data: dict):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO bitacora_actividad (usuario_id, accion, detalle)
            VALUES (%s, %s, %s)
            """,
            (
                data.get('usuario_id'),
                data['accion'],
                data.get('detalle'),
            ),
        )
        conn.commit()
        nuevo_id = cur.lastrowid
        conn.close()
        return self.get_by_id(nuevo_id)

    def delete(self, id):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("DELETE FROM bitacora_actividad WHERE id=%s", (id,))
        conn.commit()
        conn.close()