class Hotel:
    def __init__(self, id=None, nombre='', direccion='', categoria=3, telefono='', email=''):
        self.id = id; self.nombre = nombre; self.direccion = direccion
        self.categoria = categoria; self.telefono = telefono; self.email = email
    def to_dict(self):
        return {'id': self.id, 'nombre': self.nombre, 'direccion': self.direccion,
                'categoria': self.categoria, 'telefono': self.telefono, 'email': self.email}
    @staticmethod
    def from_row(row):
        return Hotel(id=row['id'], nombre=row['nombre'], direccion=row['direccion'],
                     categoria=row['categoria'], telefono=row['telefono'], email=row['email'])