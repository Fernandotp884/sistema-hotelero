from flask import Blueprint, request, jsonify
from services.pago_service import PagoService
pago_bp = Blueprint('pago', __name__); service = PagoService()
@pago_bp.route('/pagos', methods=['POST'])
def agregar(): return jsonify(service.agregar(request.json)), 201
@pago_bp.route('/pagos/<int:id>', methods=['DELETE'])
def eliminar(id): service.eliminar(id); return '', 204