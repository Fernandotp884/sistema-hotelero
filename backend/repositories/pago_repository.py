from database.connection import get_connection
from models.pago import Pago

class PagoRepository:
    def get_by_reserva(self, reserva_id):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM pagos WHERE reserva_id=%s", (reserva_id,))
        rows = cur.fetchall(); conn.close()
        return [Pago.from_row(r) for r in rows]
    def create(self, p: Pago):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("INSERT INTO pagos (reserva_id,monto,metodo,referencia) VALUES (%s,%s,%s,%s)",
                    (p.reserva_id, p.monto, p.metodo, p.referencia))
        conn.commit(); p.id = cur.lastrowid; conn.close(); return p
    def delete(self, id):
        conn = get_connection(); cur = conn.cursor()
        cur.execute("DELETE FROM pagos WHERE id=%s", (id,))
        conn.commit(); conn.close()