from flask import Blueprint, request, jsonify
from services.servicio_service import ServicioService
servicio_bp = Blueprint('servicio', __name__); service = ServicioService()
@servicio_bp.route('/servicios', methods=['GET'])
def listar(): return jsonify(service.listar())
@servicio_bp.route('/servicios/<int:id>', methods=['GET'])
def obtener(id): return jsonify(service.obtener(id))
@servicio_bp.route('/servicios', methods=['POST'])
def crear(): return jsonify(service.crear(request.json)), 201
@servicio_bp.route('/servicios/<int:id>', methods=['PUT'])
def actualizar(id): return jsonify(service.actualizar(id, request.json))
@servicio_bp.route('/servicios/<int:id>', methods=['DELETE'])
def eliminar(id): service.eliminar(id); return '', 204