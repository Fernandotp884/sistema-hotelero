class Pago:
    def __init__(self, id=None, reserva_id=None, monto=0, metodo='efectivo', fecha=None, referencia=''):
        self.id = id; self.reserva_id = reserva_id; self.monto = monto
        self.metodo = metodo; self.fecha = fecha; self.referencia = referencia
    def to_dict(self):
        return {'id': self.id, 'reserva_id': self.reserva_id, 'monto': self.monto,
                'metodo': self.metodo, 'fecha': str(self.fecha), 'referencia': self.referencia}
    @staticmethod
    def from_row(row):
        return Pago(id=row['id'], reserva_id=row['reserva_id'], monto=float(row['monto']),
                    metodo=row['metodo'], fecha=row['fecha'], referencia=row['referencia'])