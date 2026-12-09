import mysql.connector
import os
from dotenv import load_dotenv

load_dotenv()

def obtener_conexion():
    return mysql.connector.connect(
        host=os.getenv("DB_HOST"),
        port=int(os.getenv("DB_PORT")),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        database=os.getenv("DB_NAME")
    )

if __name__ == "__main__":
    try:
        conexion = obtener_conexion()
        if conexion.is_connected():
            print("Conexion exitosa a MySQL")
            print("Base de datos: delgado_delgado")
        conexion.close()

    except mysql.connector.Error as error:
        print("Error de conexion:", error)