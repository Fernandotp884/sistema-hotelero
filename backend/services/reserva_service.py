from repositories.reserva_repository import ReservaRepository
from repositories.habitacion_repository import HabitacionRepository
from models.reserva import Reserva

class ReservaService:
    def __init__(self):
        self.repo = ReservaRepository()
        self.hab_repo = HabitacionRepository()

    def listar(self): return [r.to_dict() for r in self.repo.get_all()]

    def obtener(self, id):
        r = self.repo.get_by_id(id)
        if not r: raise ValueError('Reserva no encontrada')
        return r.to_dict()

    def crear(self, data):
        # Buscamos el objeto Habitacion real para asignárselo a la reserva
        hab = self.hab_repo.get_by_id(data.get('habitacion_id'))
        if not hab: raise ValueError('Habitación no encontrada')
        r = Reserva(cliente_id=data.get('cliente_id'), habitacion=hab,
                    fecha_inicio=data.get('fecha_inicio'), fecha_fin=data.get('fecha_fin'),
                    estado=data.get('estado','pendiente'), notas=data.get('notas',''))
        return self.repo.create(r).to_dict()

    def cancelar(self, id):
        r = self.repo.get_by_id(id)
        if not r: raise ValueError('Reserva no encontrada')
        # ¡AQUÍ SE USA EL ENCAPSULAMIENTO! El objeto se valida a sí mismo.
        r.cancelar() 
        self.repo.update(r); return r.to_dict()

    def check_in(self, id):
        r = self.repo.get_by_id(id)
        if not r: raise ValueError('Reserva no encontrada')
        r.hacer_check_in() # El objeto cambia su estado internamente de forma segura.
        self.repo.update(r); return r.to_dict()

    def eliminar(self, id): self.repo.delete(id)