from flask import Blueprint, request, jsonify
from services.sucursal_service import SucursalService
sucursal_bp = Blueprint('sucursal', __name__); service = SucursalService()
@sucursal_bp.route('/sucursales', methods=['GET'])
def listar(): return jsonify(service.listar())
@sucursal_bp.route('/sucursales/<int:id>', methods=['GET'])
def obtener(id): return jsonify(service.obtener(id))
@sucursal_bp.route('/sucursales', methods=['POST'])
def crear(): return jsonify(service.crear(request.json)), 201
@sucursal_bp.route('/sucursales/<int:id>', methods=['PUT'])
def actualizar(id): return jsonify(service.actualizar(id, request.json))
@sucursal_bp.route('/sucursales/<int:id>', methods=['DELETE'])
def eliminar(id): service.eliminar(id); return '', 204