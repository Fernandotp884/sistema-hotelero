from repositories.sucursal_repository import SucursalRepository
from models.sucursal import Sucursal

class SucursalService:
    def __init__(self): self.repo = SucursalRepository()
    def listar(self): return [s.to_dict() for s in self.repo.get_all()]
    def obtener(self, id):
        s = self.repo.get_by_id(id)
        if not s: raise ValueError('Sucursal no encontrada')
        return s.to_dict()
    def crear(self, data):
        return self.repo.create(Sucursal(hotel_id=data.get('hotel_id'), nombre=data.get('nombre',''),
            ciudad=data.get('ciudad',''), telefono=data.get('telefono',''))).to_dict()
    def actualizar(self, id, data):
        s = self.repo.get_by_id(id)
        if not s: raise ValueError('Sucursal no encontrada')
        s.hotel_id = data.get('hotel_id', s.hotel_id); s.nombre = data.get('nombre', s.nombre)
        s.ciudad = data.get('ciudad', s.ciudad); s.telefono = data.get('telefono', s.telefono)
        self.repo.update(s); return s.to_dict()
    def eliminar(self, id): self.repo.delete(id)