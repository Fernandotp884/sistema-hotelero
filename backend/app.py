from flask import Flask
from flask_cors import CORS
# Importamos todos los controladores
from controllers.hotel_controller import hotel_bp
from controllers.sucursal_controller import sucursal_bp
from controllers.habitacion_controller import habitacion_bp
from controllers.cliente_controller import cliente_bp
from controllers.servicio_controller import servicio_bp
from controllers.reserva_controller import reserva_bp
from controllers.consumo_controller import consumo_bp
from controllers.pago_controller import pago_bp
from controllers.dashboard_controller import dashboard_bp
from controllers.usuario_controller import usuario_bp
from controllers.empleado_controller import empleado_bp

app = Flask(__name__)
CORS(app) # Habilita CORS para que Flutter pueda conectarse

# Registramos todas las rutas
for bp in [hotel_bp, sucursal_bp, habitacion_bp, cliente_bp, servicio_bp,
           reserva_bp, consumo_bp, pago_bp, dashboard_bp, usuario_bp, empleado_bp]:
    app.register_blueprint(bp)

if __name__ == '__main__':
    # host='0.0.0.0' permite conexiones desde el celular o emulador
    app.run(host='0.0.0.0', port=5000, debug=True)