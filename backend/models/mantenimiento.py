class MantenimientoHabitacion:
    def __init__(
        self,
        id=None,
        habitacion_id=None,
        reportado_por=None,
        descripcion='',
        estado='pendiente',
        fecha_reporte=None,
        fecha_resolucion=None,
    ):
        self.id = id
        self.habitacion_id = habitacion_id
        self.reportado_por = reportado_por
        self.descripcion = descripcion
        self.estado = estado
        self.fecha_reporte = fecha_reporte
        self.fecha_resolucion = fecha_resolucion

    def to_dict(self):
        return {
            'id': self.id,
            'habitacion_id': self.habitacion_id,
            'reportado_por': self.reportado_por,
            'descripcion': self.descripcion,
            'estado': self.estado,
            'fecha_reporte': str(self.fecha_reporte) if self.fecha_reporte else None,
            'fecha_resolucion': str(self.fecha_resolucion) if self.fecha_resolucion else None,
        }

    @staticmethod
    def from_row(row):
        return MantenimientoHabitacion(
            id=row['id'],
            habitacion_id=row['habitacion_id'],
            reportado_por=row.get('reportado_por'),
            descripcion=row.get('descripcion', ''),
            estado=row.get('estado', 'pendiente'),
            fecha_reporte=row.get('fecha_reporte'),
            fecha_resolucion=row.get('fecha_resolucion'),
        )