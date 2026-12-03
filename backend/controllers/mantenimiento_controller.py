from flask import Blueprint, request, jsonify
from services.mantenimiento_service import MantenimientoService

mantenimiento_bp = Blueprint('mantenimiento', __name__)
service = MantenimientoService()


@mantenimiento_bp.route('/mantenimientos', methods=['GET'])
def listar():
    return jsonify(service.listar())


@mantenimiento_bp.route('/mantenimientos/<int:id>', methods=['GET'])
def obtener(id):
    return jsonify(service.obtener(id))


@mantenimiento_bp.route('/mantenimientos', methods=['POST'])
def crear():
    return jsonify(service.crear(request.json)), 201


@mantenimiento_bp.route('/mantenimientos/<int:id>', methods=['PUT'])
def actualizar(id):
    return jsonify(service.actualizar(id, request.json))


@mantenimiento_bp.route('/mantenimientos/<int:id>', methods=['DELETE'])
def eliminar(id):
    service.eliminar(id)
    return '', 204