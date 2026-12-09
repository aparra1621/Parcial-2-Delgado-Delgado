# Delgado & Delgado

## Sistema de gestión de expedientes jurídicos

Proyecto académico correspondiente al Parcial N.º 2.

## Descripción

Sistema web para la gestión de expedientes jurídicos,
que permite consultar y registrar información mediante
una API REST conectada a una base de datos relacional.

## Tecnologías utilizadas

- Python
- Flask
- MySQL
- MySQL Workbench
- HTML5
- CSS3
- JavaScript
- Postman
- Git y GitHub

## Funcionalidades

- Inicio y cierre de sesión.
- Gestión de expedientes.
- Gestión de aseguradoras.
- Gestión de abogados.
- Gestión de tipos de casos.
- Gestión de juzgados.
- Búsqueda y filtrado de expedientes.
- Reportes y estadísticas.
- API REST con métodos GET y POST.
- Protección mediante sesiones.
- Validación de registros duplicados.

## Base de datos

La base de datos delgado_delgado contiene seis tablas,
tres vistas SQL y un diseño normalizado hasta la
tercera forma normal (3FN).

## Instalación

1. Descargar o clonar el repositorio.
2. Importar 02_Backup_Publico.sql en MySQL.
   Este archivo incluye la estructura y los datos de prueba.
   El archivo 01_Estructura_Base_Datos.sql es una
   alternativa para crear solamente la estructura.
3. Crear un entorno virtual de Python:

   python -m venv venv

4. Instalar las dependencias en Windows:

   .\venv\Scripts\python.exe -m pip install -r requirements.txt

5. Crear un usuario de MySQL con permisos SELECT,
   INSERT, UPDATE y DELETE sobre delgado_delgado.
6. Copiar .env.example y renombrar la copia como .env.
7. Configurar las credenciales de MySQL y el puerto
   correspondiente a la instalación local.
8. Generar una clave secreta para SECRET_KEY:

   python -c "import secrets; print(secrets.token_hex(32))"

9. Crear el usuario administrador:

   .\venv\Scripts\python.exe crear_usuario.py

10. Ejecutar el sistema:

    .\venv\Scripts\python.exe app.py

11. Abrir el navegador en:

    http://127.0.0.1:5000/login

## Seguridad

Las contraseñas de los usuarios se almacenan mediante
hashes. Las credenciales de conexión y la clave secreta
se gestionan mediante variables de entorno.

Por seguridad, el repositorio no incluye las
credenciales privadas ni los usuarios originales.

## Propósito

Proyecto desarrollado con fines académicos para
demostrar la integración de bases de datos relacionales,
API REST y desarrollo de aplicaciones web.