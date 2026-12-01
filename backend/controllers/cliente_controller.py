from flask import Blueprint, request, jsonify
from services.cliente_service import ClienteService
cliente_bp = Blueprint('cliente', __name__); service = ClienteService()
@cliente_bp.route('/clientes', methods=['GET'])
def listar(): return jsonify(service.listar())
@cliente_bp.route('/clientes/<int:id>', methods=['GET'])
def obtener(id): return jsonify(service.obtener(id))
@cliente_bp.route('/clientes', methods=['POST'])
def crear(): return jsonify(service.crear(request.json)), 201
@cliente_bp.route('/clientes/<int:id>', methods=['PUT'])
def actualizar(id): return jsonify(service.actualizar(id, request.json))
@cliente_bp.route('/clientes/<int:id>', methods=['DELETE'])
def eliminar(id): service.eliminar(id); return '', 204