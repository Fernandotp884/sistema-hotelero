import os
from dotenv import load_dotenv
load_dotenv()

# Configuración de la base de datos. Lee las variables de entorno (útil para Render)
class Config:
    DB_HOST = os.environ.get('DB_HOST', 'localhost')
    DB_USER = os.environ.get('DB_USER', 'root')
    DB_PASSWORD = os.environ.get('DB_PASSWORD', '')
    DB_NAME = os.environ.get('DB_NAME', 'sistema_hotelero')
    DB_PORT = int(os.environ.get('DB_PORT', 3306))