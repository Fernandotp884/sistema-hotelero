from flask import Blueprint, request, jsonify
from services.consumo_service import ConsumoService
consumo_bp = Blueprint('consumo', __name__); service = ConsumoService()
@consumo_bp.route('/consumos', methods=['POST'])
def agregar(): return jsonify(service.agregar(request.json)), 201
@consumo_bp.route('/consumos/<int:id>', methods=['DELETE'])
def eliminar(id): service.eliminar(id); return '', 204