from flask import Blueprint, request, jsonify
from services.acompanante_service import AcompananteService

acompanante_bp = Blueprint('acompanante', __name__)
service = AcompananteService()


@acompanante_bp.route('/acompanantes', methods=['GET'])
def listar():
    return jsonify(service.listar())


@acompanante_bp.route('/acompanantes/<int:id>', methods=['GET'])
def obtener(id):
    return jsonify(service.obtener(id))


@acompanante_bp.route('/acompanantes', methods=['POST'])
def crear():
    return jsonify(service.crear(request.json)), 201


@acompanante_bp.route('/acompanantes/<int:id>', methods=['PUT'])
def actualizar(id):
    return jsonify(service.actualizar(id, request.json))


@acompanante_bp.route('/acompanantes/<int:id>', methods=['DELETE'])
def eliminar(id):
    service.eliminar(id)
    return '', 204