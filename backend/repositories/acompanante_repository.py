from database.connection import get_connection
from models.acompanante import HuespedAcompanante


class AcompananteRepository:
    def get_all(self):
        conn = get_connection()
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM huespedes_acompanantes ORDER BY id DESC")
        rows = cur.fetchall()
        conn.close()
        return [HuespedAcompanante.from_row(r) for r in rows]

    def get_by_id(self, id):
        conn = get_connection()
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM huespedes_acompanantes WHERE id=%s", (id,))
        row = cur.fetchone()
        conn.close()
        return HuespedAcompanante.from_row(row) if row else None

    def create(self, data: dict):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO huespedes_acompanantes
                (reserva_id, nombre_completo, parentesco_o_relacion, documento_identidad, edad)
            VALUES (%s, %s, %s, %s, %s)
            """,
            (
                data['reserva_id'],
                data['nombre_completo'],
                data.get('parentesco_o_relacion'),
                data.get('documento_identidad'),
                data.get('edad'),
            ),
        )
        conn.commit()
        nuevo_id = cur.lastrowid
        conn.close()
        return self.get_by_id(nuevo_id)

    def update(self, a: HuespedAcompanante):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute(
            """
            UPDATE huespedes_acompanantes
            SET reserva_id=%s, nombre_completo=%s, parentesco_o_relacion=%s,
                documento_identidad=%s, edad=%s
            WHERE id=%s
            """,
            (
                a.reserva_id,
                a.nombre_completo,
                a.parentesco_o_relacion,
                a.documento_identidad,
                a.edad,
                a.id,
            ),
        )
        conn.commit()
        conn.close()
        return a

    def delete(self, id):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("DELETE FROM huespedes_acompanantes WHERE id=%s", (id,))
        conn.commit()
        conn.close()