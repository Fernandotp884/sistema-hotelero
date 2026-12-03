from repositories.acompanante_repository import AcompananteRepository


class AcompananteService:
    def __init__(self):
        self.repo = AcompananteRepository()

    def listar(self):
        return [a.to_dict() for a in self.repo.get_all()]

    def obtener(self, id):
        a = self.repo.get_by_id(id)
        if not a:
            raise ValueError('Acompañante no encontrado')
        return a.to_dict()

    def crear(self, data):
        data = data or {}
        if not data.get('reserva_id') or not data.get('nombre_completo'):
            raise ValueError('reserva_id y nombre_completo son obligatorios')

        payload = {
            'reserva_id': int(data['reserva_id']),
            'nombre_completo': str(data['nombre_completo']).strip(),
            'parentesco_o_relacion': data.get('parentesco_o_relacion'),
            'documento_identidad': data.get('documento_identidad'),
            'edad': int(data['edad']) if data.get('edad') is not None else None,
        }
        return self.repo.create(payload).to_dict()

    def actualizar(self, id, data):
        a = self.repo.get_by_id(id)
        if not a:
            raise ValueError('Acompañante no encontrado')

        data = data or {}
        if 'reserva_id' in data and data['reserva_id'] is not None:
            a.reserva_id = int(data['reserva_id'])
        if 'nombre_completo' in data and data['nombre_completo'] is not None:
            a.nombre_completo = str(data['nombre_completo']).strip()
        if 'parentesco_o_relacion' in data:
            a.parentesco_o_relacion = data['parentesco_o_relacion']
        if 'documento_identidad' in data:
            a.documento_identidad = data['documento_identidad']
        if 'edad' in data:
            a.edad = int(data['edad']) if data['edad'] is not None else None

        self.repo.update(a)
        return a.to_dict()

    def eliminar(self, id):
        self.repo.delete(id)