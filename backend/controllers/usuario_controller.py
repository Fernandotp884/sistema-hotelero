from flask import Blueprint, request, jsonify
from repositories.usuario_repository import UsuarioRepository

usuario_bp = Blueprint('usuario', __name__)
repo = UsuarioRepository()


def _obtener_solicitante(data):
    solicitante_id = (
        request.headers.get('X-Usuario-Id')
        or request.args.get('solicitante_id')
        or (data or {}).get('solicitante_id')
    )
    if not solicitante_id:
        return None, jsonify({'error': 'Se requiere identificar al usuario solicitante'}), 401

    solicitante = repo.get_by_id(solicitante_id)
    if not solicitante:
        return None, jsonify({'error': 'Usuario solicitante no encontrado'}), 401

    return solicitante, None, None


@usuario_bp.route('/login', methods=['POST'])
def login():
    data = request.json or {}
    user = repo.login(data.get('username'), data.get('password'))
    if user:
        return jsonify(user.to_dict()), 200
    return jsonify({'error': 'Credenciales incorrectas'}), 401


@usuario_bp.route('/usuarios', methods=['GET'])
def listar_usuarios():
    solicitante, err_resp, err_code = _obtener_solicitante(None)
    if err_resp:
        return err_resp, err_code

    if solicitante.rol != 'admin':
        return jsonify({'error': 'Acceso denegado: solo el administrador puede ver todos los usuarios'}), 403

    usuarios = repo.get_all()
    return jsonify([u.to_dict() for u in usuarios]), 200


@usuario_bp.route('/usuarios', methods=['POST'])
def crear_usuario():
    data = request.json or {}
    solicitante, err_resp, err_code = _obtener_solicitante(data)
    if err_resp:
        return err_resp, err_code

    if solicitante.rol != 'admin':
        return jsonify({'error': 'Acceso denegado: solo el administrador puede crear usuarios'}), 403

    username = (data.get('username') or '').strip()
    password = data.get('password') or ''
    rol = (data.get('rol') or 'recepcionista').strip()

    if not username or not password:
        return jsonify({'error': 'Username y password son obligatorios'}), 400

    roles_permitidos = {'admin', 'recepcionista', 'empleado'}
    if rol not in roles_permitidos:
        return jsonify({'error': 'Rol no válido'}), 400

    if repo.get_by_username(username):
        return jsonify({'error': 'Ese nombre de usuario ya existe'}), 409

    nuevo_usuario = repo.create(username=username, password=password, rol=rol)
    return jsonify(nuevo_usuario.to_dict()), 201


@usuario_bp.route('/usuarios/<int:usuario_id>', methods=['DELETE'])
def eliminar_usuario(usuario_id):
    solicitante, err_resp, err_code = _obtener_solicitante(None)
    if err_resp:
        return err_resp, err_code

    if solicitante.rol != 'admin':
        return jsonify({'error': 'Acceso denegado: solo el administrador puede eliminar usuarios'}), 403

    if solicitante.id == usuario_id:
        return jsonify({'error': 'No puedes eliminar tu propia cuenta de administrador activa'}), 400

    objetivo = repo.get_by_id(usuario_id)
    if not objetivo:
        return jsonify({'error': 'Usuario no encontrado'}), 404

    repo.delete(usuario_id)
    return jsonify({'mensaje': 'Usuario eliminado correctamente'}), 200


@usuario_bp.route('/usuarios/<int:usuario_id>/perfil', methods=['PUT'])
def editar_perfil(usuario_id):
    data = request.json or {}
    solicitante, err_resp, err_code = _obtener_solicitante(data)
    if err_resp:
        return err_resp, err_code

    # Cada usuario solo puede editar su propio perfil
    if solicitante.id != usuario_id:
        return jsonify({'error': 'Solo puedes editar tu propio perfil'}), 403

    nuevo_username = (data.get('username') or '').strip()
    if not nuevo_username:
        return jsonify({'error': 'El nombre de usuario no puede estar vacío'}), 400

    existente = repo.get_by_username(nuevo_username)
    if existente and existente.id != usuario_id:
        return jsonify({'error': 'Ese nombre de usuario ya está en uso'}), 409

    actualizado = repo.update_perfil(usuario_id, nuevo_username)
    return jsonify(actualizado.to_dict()), 200


@usuario_bp.route('/usuarios/<int:usuario_id>/password', methods=['PUT'])
def cambiar_password(usuario_id):
    data = request.json or {}
    solicitante, err_resp, err_code = _obtener_solicitante(data)
    if err_resp:
        return err_resp, err_code

    # Cada usuario solo puede cambiar su propia contraseña
    if solicitante.id != usuario_id:
        return jsonify({'error': 'Solo puedes cambiar tu propia contraseña'}), 403

    password_actual = data.get('password_actual') or ''
    password_nueva = data.get('password_nueva') or ''

    if not password_actual or not password_nueva:
        return jsonify({'error': 'Debes ingresar tu contraseña actual y la nueva'}), 400

    if solicitante.password != password_actual:
        return jsonify({'error': 'La contraseña actual es incorrecta'}), 400

    if len(password_nueva) < 4:
        return jsonify({'error': 'La nueva contraseña debe tener al menos 4 caracteres'}), 400

    repo.update_password(usuario_id, password_nueva)
    return jsonify({'mensaje': 'Contraseña actualizada correctamente'}), 200