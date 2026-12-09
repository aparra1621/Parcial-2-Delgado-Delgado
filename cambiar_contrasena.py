from conexion import obtener_conexion
from werkzeug.security import generate_password_hash
from getpass import getpass

contrasena = getpass("Nueva contraseña del administrador: ")
confirmacion = getpass("Confirme la contraseña: ")

if not contrasena or contrasena != confirmacion:
    raise SystemExit("Las contraseñas no coinciden o estan vacias")

conexion = obtener_conexion()
cursor = conexion.cursor()

try:
    cursor.execute(
        "UPDATE usuarios SET contrasena = %s WHERE usuario = %s",
        (generate_password_hash(contrasena), "admin")
    )

    conexion.commit()
    print("Contraseña actualizada correctamente")

except Exception:
    conexion.rollback()
    raise

finally:
    cursor.close()
    conexion.close()