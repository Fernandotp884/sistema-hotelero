class Empleado:
    def __init__(self, id=None, nombre='', cargo='', telefono='', salario=0):
        self.id = id; self.nombre = nombre; self.cargo = cargo
        self.telefono = telefono; self.salario = salario
    def to_dict(self):
        return {'id': self.id, 'nombre': self.nombre, 'cargo': self.cargo,
                'telefono': self.telefono, 'salario': self.salario}
    @staticmethod
    def from_row(row):
        return Empleado(id=row['id'], nombre=row['nombre'], cargo=row['cargo'],
                        telefono=row['telefono'], salario=float(row['salario']))