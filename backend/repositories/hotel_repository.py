from database.connection import get_connection
from models.hotel import Hotel

class HotelRepository:
    # GET ALL: Lee todos los registros
    def get_all(self):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM hoteles ORDER BY nombre")
        rows = cur.fetchall(); conn.close()
        return [Hotel.from_row(r) for r in rows] # Convierte las filas a objetos Hotel

    # GET BY ID
    def get_by_id(self, id):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM hoteles WHERE id=%s", (id,))
        row = cur.fetchone(); conn.close()
        return Hotel.from_row(row) if row else None

    # CREATE: Guarda y retorna el objeto con su nuevo ID
    def create(self, h: Hotel):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("INSERT INTO hoteles (nombre,direccion,categoria,telefono,email) VALUES (%s,%s,%s,%s,%s)",
                    (h.nombre, h.direccion, h.categoria, h.telefono, h.email))
        conn.commit(); h.id = cur.lastrowid; conn.close(); return h

    # UPDATE
    def update(self, h: Hotel):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("UPDATE hoteles SET nombre=%s,direccion=%s,categoria=%s,telefono=%s,email=%s WHERE id=%s",
                    (h.nombre, h.direccion, h.categoria, h.telefono, h.email, h.id))
        conn.commit(); conn.close()

    # DELETE
    def delete(self, id):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("DELETE FROM hoteles WHERE id=%s", (id,))
        conn.commit(); conn.close()