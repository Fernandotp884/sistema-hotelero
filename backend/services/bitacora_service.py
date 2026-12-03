from repositories.bitacora_repository import BitacoraRepository


class BitacoraService:
    def __init__(self):
        self.repo = BitacoraRepository()

    def listar(self):
        return [b.to_dict() for b in self.repo.get_all()]

    def obtener(self, id):
        b = self.repo.get_by_id(id)
        if not b:
            raise ValueError('Registro de bitácora no encontrado')
        return b.to_dict()

    def crear(self, data):
        data = data or {}
        if not data.get('accion'):
            raise ValueError('accion es obligatoria')

        payload = {
            'usuario_id': data.get('usuario_id'),
            'accion': str(data['accion']).strip(),
            'detalle': data.get('detalle'),
        }
        return self.repo.create(payload).to_dict()

    def eliminar(self, id):
        self.repo.delete(id)