from database.connection import get_connection
from models.promocion import Promocion


class PromocionRepository:
    def get_all(self):
        conn = get_connection()
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM promociones ORDER BY id DESC")
        rows = cur.fetchall()
        conn.close()
        return [Promocion.from_row(r) for r in rows]

    def get_by_id(self, id):
        conn = get_connection()
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM promociones WHERE id=%s", (id,))
        row = cur.fetchone()
        conn.close()
        return Promocion.from_row(row) if row else None

    def create(self, data: dict):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO promociones
                (sucursal_id, nombre, codigo, descuento_porcentaje, fecha_inicio, fecha_fin, activa)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
            """,
            (
                data.get('sucursal_id'),
                data['nombre'],
                data.get('codigo'),
                data.get('descuento_porcentaje', 0.0),
                data['fecha_inicio'],
                data['fecha_fin'],
                1 if data.get('activa', True) else 0,
            ),
        )
        conn.commit()
        nuevo_id = cur.lastrowid
        conn.close()
        return self.get_by_id(nuevo_id)

    def update(self, p: Promocion):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute(
            """
            UPDATE promociones
            SET sucursal_id=%s, nombre=%s, codigo=%s, descuento_porcentaje=%s,
                fecha_inicio=%s, fecha_fin=%s, activa=%s
            WHERE id=%s
            """,
            (
                p.sucursal_id,
                p.nombre,
                p.codigo,
                p.descuento_porcentaje,
                p.fecha_inicio,
                p.fecha_fin,
                1 if p.activa else 0,
                p.id,
            ),
        )
        conn.commit()
        conn.close()
        return p

    def delete(self, id):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("DELETE FROM promociones WHERE id=%s", (id,))
        conn.commit()
        conn.close()