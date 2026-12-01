from database.connection import get_connection

class ConsumoRepository:
    def create(self, data):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("INSERT INTO consumos (reserva_id,servicio_id,cantidad) VALUES (%s,%s,%s)",
                    (data['reserva_id'], data['servicio_id'], data['cantidad']))
        conn.commit(); new_id = cur.lastrowid; conn.close(); return new_id
    def delete(self, id):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("DELETE FROM consumos WHERE id=%s", (id,))
        conn.commit(); conn.close()