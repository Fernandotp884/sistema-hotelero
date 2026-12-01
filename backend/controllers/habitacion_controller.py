from flask import Blueprint, request, jsonify
from services.habitacion_service import HabitacionService
habitacion_bp = Blueprint('habitacion', __name__); service = HabitacionService()
@habitacion_bp.route('/habitaciones', methods=['GET'])
def listar(): return jsonify(service.listar())
@habitacion_bp.route('/habitaciones/<int:id>', methods=['GET'])
def obtener(id): return jsonify(service.obtener(id))
@habitacion_bp.route('/habitaciones', methods=['POST'])
def crear(): return jsonify(service.crear(request.json)), 201
@habitacion_bp.route('/habitaciones/<int:id>', methods=['PUT'])
def actualizar(id): return jsonify(service.actualizar(id, request.json))
@habitacion_bp.route('/habitaciones/<int:id>', methods=['DELETE'])
def eliminar(id): service.eliminar(id); return '', 204