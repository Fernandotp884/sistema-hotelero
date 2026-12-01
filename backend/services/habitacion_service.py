from repositories.habitacion_repository import HabitacionRepository
from models.habitacion import HabitacionSimple, HabitacionDoble, Suite

class HabitacionService:
    def __init__(self): self.repo = HabitacionRepository()
    def listar(self): return [h.to_dict() for h in self.repo.get_all()]
    def obtener(self, id):
        h = self.repo.get_by_id(id)
        if not h: raise ValueError('Habitación no encontrada')
        return h.to_dict()
    def crear(self, data):
        tipo = data.get('tipo')
        base = dict(sucursal_id=data.get('sucursal_id'), numero=data.get('numero'),
            tarifa_base=float(data.get('tarifa_base',0)), estado=data.get('estado','disponible'),
            tiene_jacuzzi=bool(data.get('tiene_jacuzzi', False)))
        if tipo == 'simple': h = HabitacionSimple(**base)
        elif tipo == 'doble': h = HabitacionDoble(**base)
        elif tipo == 'suite': h = Suite(**base)
        else: raise ValueError('Tipo inválido')
        return self.repo.create(h).to_dict()
    def actualizar(self, id, data):
        h = self.repo.get_by_id(id)
        if not h: raise ValueError('Habitación no encontrada')
        h.sucursal_id = data.get('sucursal_id', h.sucursal_id); h.numero = data.get('numero', h.numero)
        h.tarifa_base = float(data.get('tarifa_base', h.tarifa_base)); h.estado = data.get('estado', h.estado)
        h.tiene_jacuzzi = bool(data.get('tiene_jacuzzi', h.tiene_jacuzzi))
        self.repo.update(h); return h.to_dict()
    def eliminar(self, id): self.repo.delete(id)