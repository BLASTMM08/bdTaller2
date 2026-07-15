from flask import Blueprint, request, jsonify
from db import get_connection

usuarios_bp = Blueprint("usuarios", __name__)

@usuarios_bp.get("")
def listar_usuarios():
    conn = get_connection()
    cur = conn.cursor(dictionary=True)
    cur.execute("""
        SELECT u.id_usuario, u.nombre, u.apellido, u.email,
               u.telefono, r.nombre AS rol, u.activo
        FROM usuario u
        JOIN rol r ON r.id_rol = u.id_rol
        ORDER BY u.id_usuario
    """)
    datos = cur.fetchall()
    cur.close()
    conn.close()
    return jsonify(datos), 200

@usuarios_bp.get("/<int:id_usuario>")
def obtener_usuario(id_usuario):
    conn = get_connection()
    cur = conn.cursor(dictionary=True)
    cur.execute("SELECT * FROM usuario WHERE id_usuario = %s", (id_usuario,))
    usuario = cur.fetchone()
    cur.close()
    conn.close()
    if not usuario:
        return jsonify({"error": "Usuario no encontrado"}), 404
    return jsonify(usuario), 200

@usuarios_bp.post("")
def crear_usuario():
    data = request.get_json(silent=True) or {}
    requeridos = ["nombre", "apellido", "email", "id_rol"]
    faltan = [c for c in requeridos if c not in data]
    if faltan:
        return jsonify({"error": f"Faltan campos: {', '.join(faltan)}"}), 400

    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute("""
            INSERT INTO usuario (nombre, apellido, email, telefono, id_rol, activo)
            VALUES (%s, %s, %s, %s, %s, %s)
        """, (
            data["nombre"], data["apellido"], data["email"],
            data.get("telefono"), data["id_rol"], data.get("activo", True),
        ))
        conn.commit()
        nuevo_id = cur.lastrowid
    except Exception as e:
        conn.rollback()
        return jsonify({"error": str(e)}), 400
    finally:
        cur.close()
        conn.close()
    return jsonify({"mensaje": "Usuario creado", "id_usuario": nuevo_id}), 201

@usuarios_bp.put("/<int:id_usuario>")
def actualizar_usuario(id_usuario):
    data = request.get_json(silent=True) or {}
    campos = {k: data[k] for k in ("nombre", "apellido", "email", "telefono", "id_rol", "activo") if k in data}
    if not campos:
        return jsonify({"error": "No hay campos para actualizar"}), 400

    set_sql = ", ".join(f"{c} = %s" for c in campos)
    valores = list(campos.values()) + [id_usuario]

    conn = get_connection()
    cur = conn.cursor()
    cur.execute(f"UPDATE usuario SET {set_sql} WHERE id_usuario = %s", valores)
    conn.commit()
    afectadas = cur.rowcount
    cur.close()
    conn.close()
    if afectadas == 0:
        return jsonify({"error": "Usuario no encontrado"}), 404
    return jsonify({"mensaje": "Usuario actualizado"}), 200

@usuarios_bp.delete("/<int:id_usuario>")
def eliminar_usuario(id_usuario):
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("UPDATE usuario SET activo = FALSE WHERE id_usuario = %s", (id_usuario,))
    conn.commit()
    afectadas = cur.rowcount
    cur.close()
    conn.close()
    if afectadas == 0:
        return jsonify({"error": "Usuario no encontrado"}), 404
    return jsonify({"mensaje": "Usuario desactivado (borrado lógico)"}), 200
