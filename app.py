from flask import Flask, jsonify, request, session, render_template, redirect
import os
from conexion import obtener_conexion
from werkzeug.security import check_password_hash
import mysql.connector

app = Flask(__name__)

app.secret_key = os.environ["SECRET_KEY"]
app.config["SESSION_COOKIE_HTTPONLY"] = True
app.config["SESSION_COOKIE_SAMESITE"] = "Lax"


# Funcion para consultar la base de datos
def consultar(sql, parametros=()):
    conexion = obtener_conexion()
    try:
        cursor = conexion.cursor(dictionary=True)
        try:
            cursor.execute(sql, parametros)
            return cursor.fetchall()
        finally:
            cursor.close()
    finally:
        conexion.close()


# Ruta principal
@app.route("/", methods=["GET"])
def inicio():
    return jsonify({
        "sistema": "Delgado & Delgado",
        "mensaje": "API REST funcionando correctamente",
        "version": "1.0"
    })


# Consultar aseguradoras
@app.route("/api/aseguradoras", methods=["GET"])
def aseguradoras():
    return jsonify(consultar(
        "SELECT * FROM aseguradoras"
    ))


# Consultar tipos de casos
@app.route("/api/tipos-caso", methods=["GET"])
def tipos_caso():
    return jsonify(consultar(
        "SELECT * FROM tipos_caso"
    ))


# Consultar abogados
@app.route("/api/abogados", methods=["GET"])
def abogados():
    return jsonify(consultar(
        "SELECT * FROM abogados"
    ))


# Consultar juzgados
@app.route("/api/juzgados", methods=["GET"])
def juzgados():
    return jsonify(consultar(
        "SELECT * FROM juzgados"
    ))


# Consultar expedientes
@app.route("/api/expedientes", methods=["GET"])
def expedientes():
    return jsonify(consultar(
        "SELECT * FROM vw_expedientes_completos"
    ))


# Consultar resumen de estados
@app.route("/api/resumen", methods=["GET"])
def resumen():
    return jsonify(consultar(
        "SELECT * FROM vw_resumen_estados"
    ))


# Consultar expedientes por aseguradora
@app.route("/api/reportes/aseguradoras", methods=["GET"])
def reporte_aseguradoras():
    return jsonify(consultar(
        "SELECT * FROM vw_expedientes_aseguradoras"
    ))


# Manejo de errores de base de datos
@app.errorhandler(mysql.connector.Error)
def error_base_datos(error):
    app.logger.error("Error de base de datos: %s", error)
    return jsonify({
        "error": "Error de base de datos"
    }), 500

# Funcion para insertar registros
def insertar(sql, parametros):
    conexion = obtener_conexion()
    try:
        cursor = conexion.cursor()
        try:
            cursor.execute(sql, parametros)
            conexion.commit()
            return cursor.lastrowid
        except Exception:
            conexion.rollback()
            raise
        finally:
            cursor.close()
    finally:
        conexion.close()


# Crear un nuevo expediente
@app.route("/api/expedientes", methods=["POST"])
def crear_expediente():
    datos = request.get_json(silent=True)

    if not isinstance(datos, dict):
        return jsonify({
            "error": "Debe enviar datos en formato JSON"
        }), 400

    campos = [
        "conductor",
        "numero_caso",
        "id_aseguradora",
        "id_tipo_caso",
        "id_abogado",
        "id_juzgado",
        "fecha_inicio"
    ]

    for campo in campos:
        if datos.get(campo) in (None, ""):
            return jsonify({
                "error": f"El campo {campo} es obligatorio"
            }), 400

    estado = datos.get("estado", "Pendiente")

    if estado not in ["Pendiente", "En curso", "Cerrado"]:
        return jsonify({
            "error": "Estado no valido"
        }), 400

    sql = """
        INSERT INTO expedientes (
            conductor,
            numero_caso,
            id_aseguradora,
            id_tipo_caso,
            id_abogado,
            id_juzgado,
            fecha_inicio,
            fecha_finalizacion,
            formato,
            estado
        ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
    """

    parametros = (
        datos["conductor"],
        datos["numero_caso"],
        datos["id_aseguradora"],
        datos["id_tipo_caso"],
        datos["id_abogado"],
        datos["id_juzgado"],
        datos["fecha_inicio"],
        datos.get("fecha_finalizacion"),
        datos.get("formato"),
        estado
    )

    try:
        id_expediente = insertar(sql, parametros)

        return jsonify({
            "mensaje": "Expediente creado correctamente",
            "id_expediente": id_expediente
        }), 201

    except mysql.connector.IntegrityError as error:
        if error.errno == 1062:
            return jsonify({
                "error": "El numero de caso ya existe"
            }), 409

        return jsonify({
            "error": "Verifique los identificadores relacionados"
        }), 400

    except mysql.connector.DataError:
        return jsonify({
            "error": "Los datos ingresados no son validos"
        }), 400

# Registrar aseguradoras
@app.route("/api/aseguradoras", methods=["POST"])
def crear_aseguradora():
    datos = request.get_json(silent=True)

    if not isinstance(datos, dict) or not datos.get("nombre"):
        return jsonify({"error": "Nombre obligatorio"}), 400

    try:
        nuevo_id = insertar(
            "INSERT INTO aseguradoras (nombre) VALUES (%s)",
            (datos["nombre"],)
        )

        return jsonify({
            "mensaje": "Aseguradora registrada correctamente",
            "id_aseguradora": nuevo_id
        }), 201

    except mysql.connector.IntegrityError:
        return jsonify({
            "error": "La aseguradora ya existe"
        }), 409


# Registrar tipos de casos
@app.route("/api/tipos-caso", methods=["POST"])
def crear_tipo_caso():
    datos = request.get_json(silent=True)

    if not isinstance(datos, dict) or not datos.get("nombre"):
        return jsonify({"error": "Nombre obligatorio"}), 400

    try:
        nuevo_id = insertar(
            "INSERT INTO tipos_caso (nombre) VALUES (%s)",
            (datos["nombre"],)
        )

        return jsonify({
            "mensaje": "Tipo de caso registrado correctamente",
            "id_tipo_caso": nuevo_id
        }), 201

    except mysql.connector.IntegrityError:
        return jsonify({
            "error": "El tipo de caso ya existe"
        }), 409


# Registrar abogados
@app.route("/api/abogados", methods=["POST"])
def crear_abogado():
    datos = request.get_json(silent=True)

    if not isinstance(datos, dict):
        return jsonify({"error": "JSON obligatorio"}), 400

    if not datos.get("nombre") or not datos.get("apellido"):
        return jsonify({
            "error": "Nombre y apellido obligatorios"
        }), 400

    try:
        nuevo_id = insertar(
            """INSERT INTO abogados
            (nombre, apellido, correo, telefono)
            VALUES (%s, %s, %s, %s)""",
            (
                datos["nombre"],
                datos["apellido"],
                datos.get("correo"),
                datos.get("telefono")
            )
        )

        return jsonify({
            "mensaje": "Abogado registrado correctamente",
            "id_abogado": nuevo_id
        }), 201

    except mysql.connector.IntegrityError:
        return jsonify({
            "error": "El correo ya existe"
        }), 409


# Registrar juzgados
@app.route("/api/juzgados", methods=["POST"])
def crear_juzgado():
    datos = request.get_json(silent=True)

    if not isinstance(datos, dict) or not datos.get("nombre"):
        return jsonify({"error": "Nombre obligatorio"}), 400

    nuevo_id = insertar(
        """INSERT INTO juzgados (nombre, ubicacion)
        VALUES (%s, %s)""",
        (
            datos["nombre"],
            datos.get("ubicacion")
        )
    )

    return jsonify({
        "mensaje": "Juzgado registrado correctamente",
        "id_juzgado": nuevo_id
    }), 201

# Inicio de sesion
@app.route("/api/login", methods=["POST"])
def login():
    datos = request.get_json(silent=True)

    if not isinstance(datos, dict):
        return jsonify({
            "error": "Debe enviar datos JSON"
        }), 400

    usuario = datos.get("usuario")
    contrasena = datos.get("contrasena")

    if not isinstance(usuario, str) or not isinstance(contrasena, str):
        return jsonify({
            "error": "Usuario y contraseña obligatorios"
        }), 400

    if not usuario or not contrasena:
        return jsonify({
            "error": "Usuario y contraseña obligatorios"
        }), 400

    resultado = consultar(
        "SELECT * FROM usuarios WHERE usuario = %s",
        (usuario,)
    )

    if not resultado:
        return jsonify({
            "error": "Credenciales incorrectas"
        }), 401

    registro = resultado[0]

    if not check_password_hash(
        registro["contrasena"], contrasena
    ):
        return jsonify({
            "error": "Credenciales incorrectas"
        }), 401
    
    session.clear()
    session["id_usuario"] = registro["id_usuario"]
    session["usuario"] = registro["usuario"]
    session["rol"] = registro["rol"]

    return jsonify({
        "mensaje": "Inicio de sesion exitoso",
        "id_usuario": registro["id_usuario"],
        "usuario": registro["usuario"],
        "rol": registro["rol"]
    }), 200

# Proteger las rutas de la API
@app.before_request
def verificar_sesion():
    if request.path.startswith("/api/"):
        if request.path == "/api/login":
            return None

        if "id_usuario" not in session:
            return jsonify({
                "error": "Debe iniciar sesion"
            }), 401


# Consultar sesion activa
@app.route("/api/sesion", methods=["GET"])
def sesion_activa():
    return jsonify({
        "usuario": session["usuario"],
        "rol": session["rol"]
    })


# Cerrar sesion
@app.route("/api/logout", methods=["POST"])
def logout():
    session.clear()

    return jsonify({
        "mensaje": "Sesion cerrada correctamente"
    }), 200

# Interfaz grafica
@app.route("/login")
def pagina_login():
    return render_template("login.html")


@app.route("/sistema")
def pagina_sistema():
    if "id_usuario" not in session:
        return redirect("/login")

    return render_template("index.html")

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000)