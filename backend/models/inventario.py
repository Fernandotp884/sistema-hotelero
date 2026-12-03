class InventarioInsumo:
    def __init__(
        self,
        id=None,
        sucursal_id=None,
        nombre='',
        categoria='general',
        cantidad_actual=0,
        stock_minimo=5,
        actualizado_en=None,
    ):
        self.id = id
        self.sucursal_id = sucursal_id
        self.nombre = nombre
        self.categoria = categoria
        self.cantidad_actual = cantidad_actual
        self.stock_minimo = stock_minimo
        self.actualizado_en = actualizado_en

    @property
    def bajo_stock(self) -> bool:
        return int(self.cantidad_actual) <= int(self.stock_minimo)

    def to_dict(self):
        return {
            'id': self.id,
            'sucursal_id': self.sucursal_id,
            'nombre': self.nombre,
            'categoria': self.categoria,
            'cantidad_actual': int(self.cantidad_actual),
            'stock_minimo': int(self.stock_minimo),
            'bajo_stock': self.bajo_stock,
            'actualizado_en': str(self.actualizado_en) if self.actualizado_en else None,
        }

    @staticmethod
    def from_row(row):
        return InventarioInsumo(
            id=row['id'],
            sucursal_id=row['sucursal_id'],
            nombre=row.get('nombre', ''),
            categoria=row.get('categoria', 'general'),
            cantidad_actual=int(row.get('cantidad_actual', 0)),
            stock_minimo=int(row.get('stock_minimo', 5)),
            actualizado_en=row.get('actualizado_en'),
        )