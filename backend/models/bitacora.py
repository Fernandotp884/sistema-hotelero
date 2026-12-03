class BitacoraActividad:
    def __init__(
        self,
        id=None,
        usuario_id=None,
        accion='',
        detalle=None,
        fecha=None,
    ):
        self.id = id
        self.usuario_id = usuario_id
        self.accion = accion
        self.detalle = detalle
        self.fecha = fecha

    def to_dict(self):
        return {
            'id': self.id,
            'usuario_id': self.usuario_id,
            'accion': self.accion,
            'detalle': self.detalle,
            'fecha': str(self.fecha) if self.fecha else None,
        }

    @staticmethod
    def from_row(row):
        return BitacoraActividad(
            id=row['id'],
            usuario_id=row.get('usuario_id'),
            accion=row.get('accion', ''),
            detalle=row.get('detalle'),
            fecha=row.get('fecha'),
        )