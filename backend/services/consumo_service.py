from repositories.consumo_repository import ConsumoRepository
from repositories.reserva_repository import ReservaRepository
from repositories.servicio_repository import ServicioRepository

class ConsumoService:
    def __init__(self):
        self.repo = ConsumoRepository()
        self.res_repo = ReservaRepository()
        self.ser_repo = ServicioRepository()
    def agregar(self, data):
        reserva = self.res_repo.get_by_id(data['reserva_id'])
        servicio = self.ser_repo.get_by_id(data['servicio_id'])
        if not reserva or not servicio: raise ValueError('Reserva o servicio no encontrado')
        self.repo.create(data)
        return self.res_repo.get_by_id(data['reserva_id']).to_dict()
    def eliminar(self, id): self.repo.delete(id)