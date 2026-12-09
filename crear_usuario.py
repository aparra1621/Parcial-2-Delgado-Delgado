from conexion import obtener_conexion
from werkzeug.security import generate_password_hash
from getpass import getpass

usuario = "admin"
contrasena = getpass("Ingrese la contraseña del administrador: ")

if not contrasena:
    raise SystemExit("La contraseña no puede estar vacia")

contrasena_hash = generate_password_hash(contrasena)

conexion = obtener_conexion()
cursor = conexion.cursor()

try:
    sql = """
        INSERT INTO usuarios (usuario, contrasena, rol)
        VALUES (%s, %s, %s)
    """

    cursor.execute(sql, (
        usuario,
        contrasena_hash,
        "Administrador"
    ))

    conexion.commit()
    print("Usuario administrador creado correctamente")

except Exception as error:
    conexion.rollback()
    print("Error:", error)

finally:
    cursor.close()
    conexion.close()