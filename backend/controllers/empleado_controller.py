from flask import Blueprint, request, jsonify
from repositories.empleado_repository import EmpleadoRepository
from models.empleado import Empleado

empleado_bp = Blueprint('empleado', __name__)
repo = EmpleadoRepository()

@empleado_bp.route('/empleados', methods=['GET'])
def listar(): return jsonify([e.to_dict() for e in repo.get_all()])

@empleado_bp.route('/empleados', methods=['POST'])
def crear():
    data = request.json
    e = Empleado(nombre=data['nombre'], cargo=data['cargo'], telefono=data['telefono'], salario=float(data['salario']))
    return jsonify(repo.create(e).to_dict()), 201

@empleado_bp.route('/empleados/<int:id>', methods=['PUT'])
def actualizar(id):
    data = request.json
    e = Empleado(id=id, nombre=data['nombre'], cargo=data['cargo'], telefono=data['telefono'], salario=float(data['salario']))
    repo.update(e)
    return jsonify(e.to_dict())

@empleado_bp.route('/empleados/<int:id>', methods=['DELETE'])
def eliminar(id): repo.delete(id); return '', 204