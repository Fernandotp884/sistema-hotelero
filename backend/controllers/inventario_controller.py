from flask import Blueprint, request, jsonify
from services.inventario_service import InventarioService

inventario_bp = Blueprint('inventario', __name__)
service = InventarioService()


@inventario_bp.route('/inventario', methods=['GET'])
def listar():
    return jsonify(service.listar())


@inventario_bp.route('/inventario/<int:id>', methods=['GET'])
def obtener(id):
    return jsonify(service.obtener(id))


@inventario_bp.route('/inventario', methods=['POST'])
def crear():
    return jsonify(service.crear(request.json)), 201


@inventario_bp.route('/inventario/<int:id>', methods=['PUT'])
def actualizar(id):
    return jsonify(service.actualizar(id, request.json))


@inventario_bp.route('/inventario/<int:id>', methods=['DELETE'])
def eliminar(id):
    service.eliminar(id)
    return '', 204