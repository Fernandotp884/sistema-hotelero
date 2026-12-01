from repositories.hotel_repository import HotelRepository
from models.hotel import Hotel

class HotelService:
    def __init__(self): self.repo = HotelRepository()
    def listar(self): return [h.to_dict() for h in self.repo.get_all()]
    def obtener(self, id):
        h = self.repo.get_by_id(id)
        if not h: raise ValueError('Hotel no encontrado')
        return h.to_dict()
    def crear(self, data):
        return self.repo.create(Hotel(nombre=data.get('nombre',''), direccion=data.get('direccion',''),
            categoria=int(data.get('categoria',3)), telefono=data.get('telefono',''),
            email=data.get('email',''))).to_dict()
    def actualizar(self, id, data):
        h = self.repo.get_by_id(id)
        if not h: raise ValueError('Hotel no encontrado')
        h.nombre = data.get('nombre', h.nombre); h.direccion = data.get('direccion', h.direccion)
        h.categoria = int(data.get('categoria', h.categoria)); h.telefono = data.get('telefono', h.telefono)
        h.email = data.get('email', h.email)
        self.repo.update(h); return h.to_dict()
    def eliminar(self, id): self.repo.delete(id)