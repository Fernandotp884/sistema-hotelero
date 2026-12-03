from repositories.inventario_repository import InventarioRepository


class InventarioService:
    def __init__(self):
        self.repo = InventarioRepository()

    def listar(self):
        return [i.to_dict() for i in self.repo.get_all()]

    def obtener(self, id):
        i = self.repo.get_by_id(id)
        if not i:
            raise ValueError('Insumo de inventario no encontrado')
        return i.to_dict()

    def crear(self, data):
        data = data or {}
        if not data.get('sucursal_id') or not data.get('nombre'):
            raise ValueError('sucursal_id y nombre son obligatorios')

        cantidad = int(data.get('cantidad_actual', 0))
        stock_min = int(data.get('stock_minimo', 5))
        if cantidad < 0 or stock_min < 0:
            raise ValueError('Las cantidades y stock mínimo no pueden ser negativos')

        payload = {
            'sucursal_id': int(data['sucursal_id']),
            'nombre': str(data['nombre']).strip(),
            'categoria': str(data.get('categoria', 'general')).strip(),
            'cantidad_actual': cantidad,
            'stock_minimo': stock_min,
        }
        return self.repo.create(payload).to_dict()

    def actualizar(self, id, data):
        i = self.repo.get_by_id(id)
        if not i:
            raise ValueError('Insumo de inventario no encontrado')

        data = data or {}
        if 'sucursal_id' in data and data['sucursal_id'] is not None:
            i.sucursal_id = int(data['sucursal_id'])
        if 'nombre' in data and data['nombre'] is not None:
            i.nombre = str(data['nombre']).strip()
        if 'categoria' in data and data['categoria'] is not None:
            i.categoria = str(data['categoria']).strip()
        if 'cantidad_actual' in data and data['cantidad_actual'] is not None:
            cantidad = int(data['cantidad_actual'])
            if cantidad < 0:
                raise ValueError('cantidad_actual no puede ser negativa')
            i.cantidad_actual = cantidad
        if 'stock_minimo' in data and data['stock_minimo'] is not None:
            stock_min = int(data['stock_minimo'])
            if stock_min < 0:
                raise ValueError('stock_minimo no puede ser negativo')
            i.stock_minimo = stock_min

        self.repo.update(i)
        return i.to_dict()

    def eliminar(self, id):
        self.repo.delete(id)