class HuespedAcompanante:
    def __init__(
        self,
        id=None,
        reserva_id=None,
        nombre_completo='',
        parentesco_o_relacion=None,
        documento_identidad=None,
        edad=None,
    ):
        self.id = id
        self.reserva_id = reserva_id
        self.nombre_completo = nombre_completo
        self.parentesco_o_relacion = parentesco_o_relacion
        self.documento_identidad = documento_identidad
        self.edad = edad

    def to_dict(self):
        return {
            'id': self.id,
            'reserva_id': self.reserva_id,
            'nombre_completo': self.nombre_completo,
            'parentesco_o_relacion': self.parentesco_o_relacion,
            'documento_identidad': self.documento_identidad,
            'edad': self.edad,
        }

    @staticmethod
    def from_row(row):
        return HuespedAcompanante(
            id=row['id'],
            reserva_id=row['reserva_id'],
            nombre_completo=row.get('nombre_completo', ''),
            parentesco_o_relacion=row.get('parentesco_o_relacion'),
            documento_identidad=row.get('documento_identidad'),
            edad=row.get('edad'),
        )