class Sucursal:
    def __init__(self, id=None, hotel_id=None, nombre='', ciudad='', telefono=''):
        self.id = id; self.hotel_id = hotel_id; self.nombre = nombre
        self.ciudad = ciudad; self.telefono = telefono
    def to_dict(self):
        return {'id': self.id, 'hotel_id': self.hotel_id, 'nombre': self.nombre,
                'ciudad': self.ciudad, 'telefono': self.telefono}
    @staticmethod
    def from_row(row):
        return Sucursal(id=row['id'], hotel_id=row['hotel_id'], nombre=row['nombre'],
                        ciudad=row['ciudad'], telefono=row['telefono'])