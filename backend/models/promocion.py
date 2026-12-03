class Promocion:
    def __init__(
        self,
        id=None,
        sucursal_id=None,
        nombre='',
        codigo=None,
        descuento_porcentaje=0.0,
        fecha_inicio=None,
        fecha_fin=None,
        activa=True,
    ):
        self.id = id
        self.sucursal_id = sucursal_id
        self.nombre = nombre
        self.codigo = codigo
        self.descuento_porcentaje = descuento_porcentaje
        self.fecha_inicio = fecha_inicio
        self.fecha_fin = fecha_fin
        self.activa = activa

    def calcular_total_con_descuento(self, monto_base: float) -> float:
        if not self.activa:
            return float(monto_base)
        factor = max(0.0, 1.0 - (float(self.descuento_porcentaje) / 100.0))
        return round(float(monto_base) * factor, 2)

    def to_dict(self):
        return {
            'id': self.id,
            'sucursal_id': self.sucursal_id,
            'nombre': self.nombre,
            'codigo': self.codigo,
            'descuento_porcentaje': float(self.descuento_porcentaje),
            'fecha_inicio': str(self.fecha_inicio) if self.fecha_inicio else None,
            'fecha_fin': str(self.fecha_fin) if self.fecha_fin else None,
            'activa': bool(self.activa),
        }

    @staticmethod
    def from_row(row):
        return Promocion(
            id=row['id'],
            sucursal_id=row.get('sucursal_id'),
            nombre=row.get('nombre', ''),
            codigo=row.get('codigo'),
            descuento_porcentaje=float(row.get('descuento_porcentaje', 0.0)),
            fecha_inicio=row.get('fecha_inicio'),
            fecha_fin=row.get('fecha_fin'),
            activa=bool(row.get('activa', True)),
        )