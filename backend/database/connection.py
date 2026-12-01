import mysql.connector
from config import Config

# Función que crea y retorna una conexión a la base de datos
def get_connection():
    return mysql.connector.connect(
        host=Config.DB_HOST, user=Config.DB_USER, password=Config.DB_PASSWORD,
        database=Config.DB_NAME, port=Config.DB_PORT
    )