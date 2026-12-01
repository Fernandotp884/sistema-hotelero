from repositories.cliente_repository import ClienteRepository
from models.cliente import Cliente

class ClienteService:
    def __init__(self): self.repo = ClienteRepository()
    def listar(self): return [c.to_dict() for c in self.repo.get_all()]
    def obtener(self, id):
        c = self.repo.get_by_id(id)
        if not c: raise ValueError('Cliente no encontrado')
        return c.to_dict()
    def crear(self, data):
        return self.repo.create(Cliente(nombre=data.get('nombre',''), email=data.get('email',''),
            telefono=data.get('telefono',''), documento=data.get('documento',''))).to_dict()
    def actualizar(self, id, data):
        c = self.repo.get_by_id(id)
        if not c: raise ValueError('Cliente no encontrado')
        c.nombre = data.get('nombre', c.nombre); c.email = data.get('email', c.email)
        c.telefono = data.get('telefono', c.telefono); c.documento = data.get('documento', c.documento)
        self.repo.update(c); return c.to_dict()
    def eliminar(self, id): self.repo.delete(id)