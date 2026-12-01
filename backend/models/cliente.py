class Cliente:
    def __init__(self, id=None, nombre='', email='', telefono='', documento='', fecha_registro=None):
        self.id = id; self.nombre = nombre; self.email = email
        self.telefono = telefono; self.documento = documento; self.fecha_registro = fecha_registro
    def to_dict(self):
        return {'id': self.id, 'nombre': self.nombre, 'email': self.email,
                'telefono': self.telefono, 'documento': self.documento,
                'fecha_registro': str(self.fecha_registro) if self.fecha_registro else None}
    @staticmethod
    def from_row(row):
        return Cliente(id=row['id'], nombre=row['nombre'], email=row['email'],
                       telefono=row['telefono'], documento=row['documento'],
                       fecha_registro=row.get('fecha_registro'))