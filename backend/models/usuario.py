class Usuario:
    def __init__(self, id=None, username='', password='', rol='admin'):
        self.id = id; self.username = username; self.password = password; self.rol = rol
    def to_dict(self):
        return {'id': self.id, 'username': self.username, 'rol': self.rol}
    @staticmethod
    def from_row(row):
        return Usuario(id=row['id'], username=row['username'], password=row['password'], rol=row['rol'])