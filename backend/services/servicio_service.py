from repositories.servicio_repository import ServicioRepository
from models.servicio import ServicioUnico, ServicioPorNoche

class ServicioService:
    def __init__(self): self.repo = ServicioRepository()
    def listar(self): return [s.to_dict() for s in self.repo.get_all()]
    def obtener(self, id):
        s = self.repo.get_by_id(id)
        if not s: raise ValueError('Servicio no encontrado')
        return s.to_dict()
    def crear(self, data):
        base = dict(nombre=data.get('nombre',''), precio_base=float(data.get('precio_base',0)),
            es_por_noche=bool(data.get('es_por_noche', False)),
            categoria=data.get('categoria',''), icono=data.get('icono','star'))
        s = ServicioPorNoche(**base) if base['es_por_noche'] else ServicioUnico(**base)
        return self.repo.create(s).to_dict()
    def actualizar(self, id, data):
        s = self.repo.get_by_id(id)
        if not s: raise ValueError('Servicio no encontrado')
        s.nombre = data.get('nombre', s.nombre); s.precio_base = float(data.get('precio_base', s.precio_base))
        s.categoria = data.get('categoria', s.categoria); s.icono = data.get('icono', s.icono)
        self.repo.update(s); return s.to_dict()
    def eliminar(self, id): self.repo.delete(id)