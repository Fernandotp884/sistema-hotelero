from repositories.pago_repository import PagoRepository
from repositories.reserva_repository import ReservaRepository
from models.pago import Pago

class PagoService:
    def __init__(self):
        self.repo = PagoRepository()
        self.res_repo = ReservaRepository()
    def agregar(self, data):
        p = Pago(reserva_id=data['reserva_id'], monto=float(data['monto']),
                 metodo=data.get('metodo','efectivo'), referencia=data.get('referencia',''))
        self.repo.create(p)
        return self.res_repo.get_by_id(data['reserva_id']).to_dict()
    def eliminar(self, id): self.repo.delete(id)