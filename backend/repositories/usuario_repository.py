from database.connection import get_connection
from models.usuario import Usuario


class UsuarioRepository:
    def login(self, username, password):
        conn = get_connection()
        cur = conn.cursor(dictionary=True)
        cur.execute(
            "SELECT * FROM usuarios WHERE username=%s AND password=%s",
            (username, password),
        )
        row = cur.fetchone()
        conn.close()
        return Usuario.from_row(row) if row else None

    def get_by_id(self, usuario_id):
        conn = get_connection()
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM usuarios WHERE id=%s", (usuario_id,))
        row = cur.fetchone()
        conn.close()
        return Usuario.from_row(row) if row else None

    def get_by_username(self, username):
        conn = get_connection()
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT * FROM usuarios WHERE username=%s", (username,))
        row = cur.fetchone()
        conn.close()
        return Usuario.from_row(row) if row else None

    def create(self, username, password, rol="recepcionista"):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute(
            "INSERT INTO usuarios (username, password, rol) VALUES (%s, %s, %s)",
            (username, password, rol),
        )
        conn.commit()
        nuevo_id = cur.lastrowid
        conn.close()
        return Usuario(id=nuevo_id, username=username, password=password, rol=rol)