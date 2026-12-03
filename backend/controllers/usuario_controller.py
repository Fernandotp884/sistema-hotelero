from flask import Blueprint, request, jsonify
from repositories.usuario_repository import UsuarioRepository

usuario_bp = Blueprint('usuario', __name__)
repo = UsuarioRepository()

@usuario_bp.route('/login', methods=['POST'])
def login():
    data = request.json
    user = repo.login(data.get('username'), data.get('password'))
    if user:
        return jsonify(user.to_dict()), 200
    return jsonify({'error': 'Credenciales incorrectas'}), 401