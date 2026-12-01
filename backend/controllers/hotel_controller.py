from flask import Blueprint, request, jsonify
from services.hotel_service import HotelService
hotel_bp = Blueprint('hotel', __name__); service = HotelService()
@hotel_bp.route('/hoteles', methods=['GET'])
def listar(): return jsonify(service.listar())
@hotel_bp.route('/hoteles/<int:id>', methods=['GET'])
def obtener(id): return jsonify(service.obtener(id))
@hotel_bp.route('/hoteles', methods=['POST'])
def crear(): return jsonify(service.crear(request.json)), 201
@hotel_bp.route('/hoteles/<int:id>', methods=['PUT'])
def actualizar(id): return jsonify(service.actualizar(id, request.json))
@hotel_bp.route('/hoteles/<int:id>', methods=['DELETE'])
def eliminar(id): service.eliminar(id); return '', 204