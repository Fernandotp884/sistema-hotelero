class Consumo:
    def __init__(self, id=None, reserva_id=None, servicio=None, cantidad=1, fecha=None, noches_estadia=1):
        self.id = id; self.reserva_id = reserva_id; self.servicio = servicio
        self.cantidad = cantidad; self.fecha = fecha; self.noches_estadia = noches_estadia
    def subtotal(self):
        return self.servicio.calcular_costo(self.cantidad, self.noches_estadia) if self.servicio else 0
    def to_dict(self):
        return {'id': self.id, 'reserva_id': self.reserva_id,
                'servicio_id': self.servicio.id if self.servicio else None,
                'servicio_nombre': self.servicio.nombre if self.servicio else None,
                'servicio_icono': self.servicio.icono if self.servicio else 'star',
                'cantidad': self.cantidad, 'fecha': str(self.fecha), 'subtotal': self.subtotal()}