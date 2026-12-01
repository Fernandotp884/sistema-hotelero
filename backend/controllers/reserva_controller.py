from flask import Blueprint, request, jsonify
from services.reserva_service import ReservaService

# Creamos un "Blueprint" (una ruta modular)
reserva_bp = Blueprint('reserva', __name__)
service = ReservaService()

@reserva_bp.route('/reservas', methods=['GET'])
def listar(): 
    return jsonify(service.listar()) # GET /reservas

@reserva_bp.route('/reservas/<int:id>', methods=['GET'])
def obtener(id): 
    return jsonify(service.obtener(id)) # GET /reservas/1

@reserva_bp.route('/reservas', methods=['POST'])
def crear(): 
    return jsonify(service.crear(request.json)), 201 # POST /reservas

@reserva_bp.route('/reservas/<int:id>/cancelar', methods=['POST'])
def cancelar(id): 
    return jsonify(service.cancelar(id)) # POST /reservas/1/cancelar

@reserva_bp.route('/reservas/<int:id>/check-in', methods=['POST'])
def check_in(id): 
    return jsonify(service.check_in(id)) # POST /reservas/1/check-in

@reserva_bp.route('/reservas/<int:id>', methods=['DELETE'])
def eliminar(id): 
    service.eliminar(id); return '', 204 # DELETE /reservas/1