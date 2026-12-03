from repositories.mantenimiento_repository import MantenimientoRepository


class MantenimientoService:
    def __init__(self):
        self.repo = MantenimientoRepository()

    def listar(self):
        return [m.to_dict() for m in self.repo.get_all()]

    def obtener(self, id):
        m = self.repo.get_by_id(id)
        if not m:
            raise ValueError('Registro de mantenimiento no encontrado')
        return m.to_dict()

    def crear(self, data):
        data = data or {}
        if not data.get('habitacion_id') or not data.get('descripcion'):
            raise ValueError('habitacion_id y descripcion son obligatorios')

        estado = data.get('estado', 'pendiente')
        if estado not in ('pendiente', 'en_proceso', 'resuelto'):
            raise ValueError('Estado de mantenimiento inválido')

        payload = {
            'habitacion_id': int(data['habitacion_id']),
            'reportado_por': data.get('reportado_por'),
            'descripcion': str(data['descripcion']).strip(),
            'estado': estado,
        }
        return self.repo.create(payload).to_dict()

    def actualizar(self, id, data):
        m = self.repo.get_by_id(id)
        if not m:
            raise ValueError('Registro de mantenimiento no encontrado')

        data = data or {}
        if 'habitacion_id' in data and data['habitacion_id'] is not None:
            m.habitacion_id = int(data['habitacion_id'])
        if 'reportado_por' in data:
            m.reportado_por = data['reportado_por']
        if 'descripcion' in data and data['descripcion'] is not None:
            m.descripcion = str(data['descripcion']).strip()
        if 'estado' in data and data['estado'] is not None:
            if data['estado'] not in ('pendiente', 'en_proceso', 'resuelto'):
                raise ValueError('Estado de mantenimiento inválido')
            m.estado = data['estado']

        self.repo.update(m)
        return m.to_dict()

    def eliminar(self, id):
        self.repo.delete(id)