from abc import ABC, abstractmethod

# CLASE ABSTRACTA: No se puede instanciar directamente, sirve de plantilla.
class Habitacion(ABC):
    tipo = 'base'

    def __init__(self, id=None, sucursal_id=None, numero='', tarifa_base=0, estado='disponible', tiene_jacuzzi=False):
        self.id = id; self.sucursal_id = sucursal_id; self.numero = numero
        self.tarifa_base = tarifa_base; self.estado = estado; self.tiene_jacuzzi = tiene_jacuzzi

    # MÉTODO ABSTRACTO: Obliga a las clases hijas a implementar su propia fórmula de tarifa.
    @abstractmethod
    def calcular_tarifa(self, noches: int) -> float: 
        pass

    def to_dict(self):
        return {'id': self.id, 'sucursal_id': self.sucursal_id, 'numero': self.numero,
                'tipo': self.tipo, 'tarifa_base': self.tarifa_base, 'estado': self.estado,
                'tiene_jacuzzi': self.tiene_jacuzzi}

    # FACTORY METHOD: Recibe datos de la BD y "fabrica" el objeto correcto según su tipo.
    @staticmethod
    def from_row(row):
        tipo = row['tipo']
        base = dict(id=row['id'], sucursal_id=row['sucursal_id'], numero=row['numero'],
                    tarifa_base=float(row['tarifa_base']), estado=row['estado'],
                    tiene_jacuzzi=bool(row.get('tiene_jacuzzi', False)))
        # Aquí ocurre la magia de la POO:
        if tipo == 'simple': return HabitacionSimple(**base)
        if tipo == 'doble': return HabitacionDoble(**base)
        if tipo == 'suite': return Suite(**base)
        raise ValueError(f'Tipo desconocido: {tipo}')

# HERENCIA: HabitacionSimple hereda de Habitacion
class HabitacionSimple(Habitacion):
    tipo = 'simple'
    def calcular_tarifa(self, noches): return self.tarifa_base * noches

class HabitacionDoble(Habitacion):
    tipo = 'doble'
    def calcular_tarifa(self, noches): return self.tarifa_base * 1.3 * noches

class Suite(Habitacion):
    tipo = 'suite'
    def calcular_tarifa(self, noches):
        base = self.tarifa_base * 2 * noches
        return base * 1.15 if self.tiene_jacuzzi else base