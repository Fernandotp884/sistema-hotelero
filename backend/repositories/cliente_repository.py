from database.connection import get_connection
from models.cliente import Cliente

class ClienteRepository:
    def get_all(self):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM clientes ORDER BY nombre")
        rows = cur.fetchall(); conn.close()
        return [Cliente.from_row(r) for r in rows]
    def get_by_id(self, id):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM clientes WHERE id=%s", (id,))
        row = cur.fetchone(); conn.close()
        return Cliente.from_row(row) if row else None
    def create(self, c: Cliente):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("INSERT INTO clientes (nombre,email,telefono,documento) VALUES (%s,%s,%s,%s)",
                    (c.nombre, c.email, c.telefono, c.documento))
        conn.commit(); c.id = cur.lastrowid; conn.close(); return c
    def update(self, c: Cliente):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("UPDATE clientes SET nombre=%s,email=%s,telefono=%s,documento=%s WHERE id=%s",
                    (c.nombre, c.email, c.telefono, c.documento, c.id))
        conn.commit(); conn.close()
    def delete(self, id):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("DELETE FROM clientes WHERE id=%s", (id,))
        conn.commit(); conn.close()