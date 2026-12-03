from flask import Blueprint, request, jsonify
from services.bitacora_service import BitacoraService

bitacora_bp = Blueprint('bitacora', __name__)
service = BitacoraService()


@bitacora_bp.route('/bitacora', methods=['GET'])
def listar():
    return jsonify(service.listar())


@bitacora_bp.route('/bitacora/<int:id>', methods=['GET'])
def obtener(id):
    return jsonify(service.obtener(id))


@bitacora_bp.route('/bitacora', methods=['POST'])
def crear():
    return jsonify(service.crear(request.json)), 201


@bitacora_bp.route('/bitacora/<int:id>', methods=['DELETE'])
def eliminar(id):
    service.eliminar(id)
    return '', 204