from datetime import date

class Reserva:
    def __init__(self, id=None, cliente_id=None, habitacion=None, fecha_inicio=None, fecha_fin=None, estado='pendiente', notas=''):
        self.id = id; self.cliente_id = cliente_id
        self.habitacion = habitacion # COMPOSICIÓN: Una reserva "tiene una" habitación.
        self.fecha_inicio = fecha_inicio; self.fecha_fin = fecha_fin; self.notas = notas
        
        # ENCAPSULAMIENTO: El guion bajo indica que el estado no debe modificarse directamente desde afuera.
        self._estado = estado
        self.consumos = []; self.pagos = []

    # @property permite leer el estado (ej. reserva.estado) pero no sobrescribirlo (reserva.estado = 'x' dará error).
    @property
    def estado(self): 
        return self._estado

    def noches(self):
        if isinstance(self.fecha_inicio, str): self.fecha_inicio = date.fromisoformat(self.fecha_inicio)
        if isinstance(self.fecha_fin, str): self.fecha_fin = date.fromisoformat(self.fecha_fin)
        return (self.fecha_fin - self.fecha_inicio).days

    # POLIMORFISMO: Llama al método de la habitación sin importar si es simple, doble o suite.
    def total_habitacion(self): return self.habitacion.calcular_tarifa(self.noches()) if self.habitacion else 0
    def total_consumos(self): return sum(c.subtotal() for c in self.consumos)
    def total_pagado(self): return sum(p.monto for p in self.pagos)
    def total(self): return self.total_habitacion() + self.total_consumos()
    def saldo(self): return self.total() - self.total_pagado()

    # REGLA DE NEGOCIO: La reserva sabe cuándo puede o no cambiar de estado.
    def puede_cancelarse(self): 
        return self._estado in ('pendiente', 'confirmada')

    def cancelar(self):
        if not self.puede_cancelarse(): 
            raise Exception(f'No se puede cancelar en estado {self._estado}')
        self._estado = 'cancelada'

    def hacer_check_in(self):
        if self._estado != 'confirmada': 
            raise Exception('No se puede hacer check-in')
        self._estado = 'check_in'

    def to_dict(self):
        return {'id': self.id, 'cliente_id': self.cliente_id,
                'habitacion_id': self.habitacion.id if self.habitacion else None,
                'habitacion_numero': self.habitacion.numero if self.habitacion else None,
                'habitacion_tipo': self.habitacion.tipo if self.habitacion else None,
                'fecha_inicio': str(self.fecha_inicio), 'fecha_fin': str(self.fecha_fin),
                'noches': self.noches(), 'estado': self._estado, 'notas': self.notas,
                'total_habitacion': self.total_habitacion(),
                'total_consumos': self.total_consumos(),
                'total': self.total(), 'total_pagado': self.total_pagado(), 'saldo': self.saldo()}