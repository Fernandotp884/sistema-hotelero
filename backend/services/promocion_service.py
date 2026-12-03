from repositories.promocion_repository import PromocionRepository


class PromocionService:
    def __init__(self):
        self.repo = PromocionRepository()

    def listar(self):
        return [p.to_dict() for p in self.repo.get_all()]

    def obtener(self, id):
        p = self.repo.get_by_id(id)
        if not p:
            raise ValueError('Promoción no encontrada')
        return p.to_dict()

    def crear(self, data):
        data = data or {}
        if not data.get('nombre') or not data.get('fecha_inicio') or not data.get('fecha_fin'):
            raise ValueError('nombre, fecha_inicio y fecha_fin son obligatorios')

        descuento = float(data.get('descuento_porcentaje', 0.0))
        if descuento < 0 or descuento > 100:
            raise ValueError('El descuento debe estar entre 0 y 100')

        payload = {
            'sucursal_id': data.get('sucursal_id'),
            'nombre': str(data['nombre']).strip(),
            'codigo': data.get('codigo'),
            'descuento_porcentaje': descuento,
            'fecha_inicio': data['fecha_inicio'],
            'fecha_fin': data['fecha_fin'],
            'activa': bool(data.get('activa', True)),
        }
        return self.repo.create(payload).to_dict()

    def actualizar(self, id, data):
        p = self.repo.get_by_id(id)
        if not p:
            raise ValueError('Promoción no encontrada')

        data = data or {}
        if 'sucursal_id' in data:
            p.sucursal_id = data['sucursal_id']
        if 'nombre' in data and data['nombre'] is not None:
            p.nombre = str(data['nombre']).strip()
        if 'codigo' in data:
            p.codigo = data['codigo']
        if 'descuento_porcentaje' in data and data['descuento_porcentaje'] is not None:
            descuento = float(data['descuento_porcentaje'])
            if descuento < 0 or descuento > 100:
                raise ValueError('El descuento debe estar entre 0 y 100')
            p.descuento_porcentaje = descuento
        if 'fecha_inicio' in data and data['fecha_inicio'] is not None:
            p.fecha_inicio = data['fecha_inicio']
        if 'fecha_fin' in data and data['fecha_fin'] is not None:
            p.fecha_fin = data['fecha_fin']
        if 'activa' in data and data['activa'] is not None:
            p.activa = bool(data['activa'])

        self.repo.update(p)
        return p.to_dict()

    def eliminar(self, id):
        self.repo.delete(id)