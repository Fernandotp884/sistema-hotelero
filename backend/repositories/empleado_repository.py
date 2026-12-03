from database.connection import get_connection
from models.empleado import Empleado

class EmpleadoRepository:
    def get_all(self):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM empleados ORDER BY nombre")
        rows = cur.fetchall(); conn.close()
        return [Empleado.from_row(r) for r in rows]
    def create(self, e: Empleado):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("INSERT INTO empleados (nombre,cargo,telefono,salario) VALUES (%s,%s,%s,%s)",
                    (e.nombre, e.cargo, e.telefono, e.salario))
        conn.commit(); e.id = cur.lastrowid; conn.close(); return e
    def update(self, e: Empleado):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("UPDATE empleados SET nombre=%s,cargo=%s,telefono=%s,salario=%s WHERE id=%s",
                    (e.nombre, e.cargo, e.telefono, e.salario, e.id))
        conn.commit(); conn.close()
    def delete(self, id):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("DELETE FROM empleados WHERE id=%s", (id,))
        conn.commit(); conn.close()