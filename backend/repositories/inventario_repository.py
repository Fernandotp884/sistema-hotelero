from database.connection import get_connection
from models.inventario import InventarioInsumo


class InventarioRepository:
    def get_all(self):
        conn = get_connection()
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM inventario_insumos ORDER BY nombre ASC")
        rows = cur.fetchall()
        conn.close()
        return [InventarioInsumo.from_row(r) for r in rows]

    def get_by_id(self, id):
        conn = get_connection()
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM inventario_insumos WHERE id=%s", (id,))
        row = cur.fetchone()
        conn.close()
        return InventarioInsumo.from_row(row) if row else None

    def create(self, data: dict):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO inventario_insumos
                (sucursal_id, nombre, categoria, cantidad_actual, stock_minimo)
            VALUES (%s, %s, %s, %s, %s)
            """,
            (
                data['sucursal_id'],
                data['nombre'],
                data.get('categoria', 'general'),
                data.get('cantidad_actual', 0),
                data.get('stock_minimo', 5),
            ),
        )
        conn.commit()
        nuevo_id = cur.lastrowid
        conn.close()
        return self.get_by_id(nuevo_id)

    def update(self, i: InventarioInsumo):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute(
            """
            UPDATE inventario_insumos
            SET sucursal_id=%s, nombre=%s, categoria=%s,
                cantidad_actual=%s, stock_minimo=%s
            WHERE id=%s
            """,
            (
                i.sucursal_id,
                i.nombre,
                i.categoria,
                i.cantidad_actual,
                i.stock_minimo,
                i.id,
            ),
        )
        conn.commit()
        conn.close()
        return i

    def delete(self, id):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("DELETE FROM inventario_insumos WHERE id=%s", (id,))
        conn.commit()
        conn.close()