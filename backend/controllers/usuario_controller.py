from flask import Blueprint, request, jsonify
from repositories.usuario_repository import UsuarioRepository

usuario_bp = Blueprint('usuario', __name__)
repo = UsuarioRepository()


@usuario_bp.route('/login', methods=['POST'])
def login():
    data = request.json or {}
    user = repo.login(data.get('username'), data.get('password'))
    if user:
        return jsonify(user.to_dict()), 200
    return jsonify({'error': 'Credenciales incorrectas'}), 401


@usuario_bp.route('/usuarios', methods=['POST'])
def crear_usuario():
    data = request.json or {}

    solicitante_id = request.headers.get('X-Usuario-Id') or data.get('solicitante_id')
    if not solicitante_id:
        return jsonify({'error': 'Se requiere identificar al usuario solicitante'}), 401

    solicitante = repo.get_by_id(solicitante_id)
    if not solicitante:
        return jsonify({'error': 'Usuario solicitante no encontrado'}), 401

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