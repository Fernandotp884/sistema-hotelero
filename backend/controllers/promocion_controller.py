from flask import Blueprint, request, jsonify
from services.promocion_service import PromocionService

promocion_bp = Blueprint('promocion', __name__)
service = PromocionService()


@promocion_bp.route('/promociones', methods=['GET'])
def listar():
    return jsonify(service.listar())


@promocion_bp.route('/promociones/<int:id>', methods=['GET'])
def obtener(id):
    return jsonify(service.obtener(id))


@promocion_bp.route('/promociones', methods=['POST'])
def crear():
    return jsonify(service.crear(request.json)), 201


@promocion_bp.route('/promociones/<int:id>', methods=['PUT'])
def actualizar(id):
    return jsonify(service.actualizar(id, request.json))


@promocion_bp.route('/promociones/<int:id>', methods=['DELETE'])
def eliminar(id):
    service.eliminar(id)
    return '', 204