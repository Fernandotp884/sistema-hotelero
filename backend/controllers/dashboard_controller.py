from flask import Blueprint, jsonify
from services.dashboard_service import DashboardService
dashboard_bp = Blueprint('dashboard', __name__); service = DashboardService()
@dashboard_bp.route('/dashboard', methods=['GET'])
def obtener(): return jsonify(service.obtener())