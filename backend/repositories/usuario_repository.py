from database.connection import get_connection
from models.usuario import Usuario

class UsuarioRepository:
    def login(self, username, password):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM usuarios WHERE username=%s AND password=%s", (username, password))
        row = cur.fetchone(); conn.close()
        return Usuario.from_row(row) if row else None