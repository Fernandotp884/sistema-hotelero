from abc import ABC, abstractmethod

class Servicio(ABC):
    def __init__(self, id=None, nombre='', precio_base=0, es_por_noche=False, categoria='', icono='star'):
        self.id = id; self.nombre = nombre; self.precio_base = precio_base
        self.es_por_noche = es_por_noche; self.categoria = categoria; self.icono = icono

    @abstractmethod
    def calcular_costo(self, cantidad: int, noches: int) -> float: 
        pass

    def to_dict(self):
        return {'id': self.id, 'nombre': self.nombre, 'precio_base': self.precio_base,
                'es_por_noche': self.es_por_noche, 'categoria': self.categoria, 'icono': self.icono}

    # FACTORY: Decide si crear un servicio único (ej. Spa) o por noche (ej. Minibar)
    @staticmethod
    def from_row(row):
        base = dict(id=row['id'], nombre=row['nombre'], precio_base=float(row['precio_base']),
                    es_por_noche=bool(row['es_por_noche']), categoria=row['categoria'],
                    icono=row.get('icono', 'star'))
        return ServicioPorNoche(**base) if row['es_por_noche'] else ServicioUnico(**base)

class ServicioUnico(Servicio):
    def calcular_costo(self, cantidad, noches): return self.precio_base * cantidad

class ServicioPorNoche(Servicio):
    def calcular_costo(self, cantidad, noches): return self.precio_base * cantidad * noches