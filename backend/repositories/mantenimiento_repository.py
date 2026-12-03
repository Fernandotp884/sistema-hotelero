from datetime import datetime
from database.connection import get_connection
from models.mantenimiento import MantenimientoHabitacion


class MantenimientoRepository:
    def get_all(self):
        conn = get_connection()
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM mantenimiento_habitaciones ORDER BY id DESC")
        rows = cur.fetchall()
        conn.close()
        return [MantenimientoHabitacion.from_row(r) for r in rows]

    def get_by_id(self, id):
        conn = get_connection()
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM mantenimiento_habitaciones WHERE id=%s", (id,))
        row = cur.fetchone()
        conn.close()
        return MantenimientoHabitacion.from_row(row) if row else None

    def create(self, data: dict):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO mantenimiento_habitaciones
                (habitacion_id, reportado_por, descripcion, estado)
            VALUES (%s, %s, %s, %s)
            """,
            (
                data['habitacion_id'],
                data.get('reportado_por'),
                data['descripcion'],
                data.get('estado', 'pendiente'),
            ),
        )
        conn.commit()
        nuevo_id = cur.lastrowid
        conn.close()
        return self.get_by_id(nuevo_id)

    def update(self, m: MantenimientoHabitacion):
        conn = get_connection()
        cur = conn.cursor()
        fecha_resolucion = m.fecha_resolucion
        if m.estado == 'resuelto' and not fecha_resolucion:
            fecha_resolucion = datetime.now()
        elif m.estado != 'resuelto':
            fecha_resolucion = None

        cur.execute(
            """
            UPDATE mantenimiento_habitaciones
            SET habitacion_id=%s, reportado_por=%s, descripcion=%s,
                estado=%s, fecha_resolucion=%s
            WHERE id=%s
            """,
            (
                m.habitacion_id,
                m.reportado_por,
                m.descripcion,
                m.estado,
                fecha_resolucion,
                m.id,
            ),
        )
        conn.commit()
        conn.close()
        m.fecha_resolucion = fecha_resolucion
        return m

    def delete(self, id):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("DELETE FROM mantenimiento_habitaciones WHERE id=%s", (id,))
        conn.commit()
        conn.close()