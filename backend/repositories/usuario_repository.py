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

    def get_all(self):
        conn = get_connection()
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT id, username, password, rol FROM usuarios ORDER BY id ASC")
        rows = cur.fetchall()
        conn.close()
        return [Usuario.from_row(r) for r in rows]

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

    def update_perfil(self, usuario_id, username):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute(
            "UPDATE usuarios SET username=%s WHERE id=%s",
            (username, usuario_id),
        )
        conn.commit()
        conn.close()
        return self.get_by_id(usuario_id)

    def update_password(self, usuario_id, nueva_password):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute(
            "UPDATE usuarios SET password=%s WHERE id=%s",
            (nueva_password, usuario_id),
        )
        conn.commit()
        conn.close()
        return True

    def delete(self, usuario_id):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("DELETE FROM usuarios WHERE id=%s", (usuario_id,))
        conn.commit()
        eliminados = cur.rowcount
        conn.close()
        return eliminados > 0