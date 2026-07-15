from flask import Blueprint, request, jsonify
from db import get_connection

servicios_bp = Blueprint("servicios", __name__)

@servicios_bp.get("")
def listar_servicios():
    conn = get_connection()
    cur = conn.cursor(dictionary=True)
    cur.execute("SELECT * FROM servicio WHERE activo = TRUE ORDER BY id_servicio")
    datos = cur.fetchall()
    cur.close()
    conn.close()
    return jsonify(datos), 200

@servicios_bp.post("")
def crear_servicio():
    data = request.get_json(silent=True) or {}
    for c in ("nombre", "precio", "tipo"):
        if c not in data:
            return jsonify({"error": f"Falta el campo {c}"}), 400
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute("""
            INSERT INTO servicio (nombre, descripcion, precio, tipo, activo)
            VALUES (%s, %s, %s, %s, %s)
        """, (data["nombre"], data.get("descripcion"), data["precio"],
              data["tipo"], data.get("activo", True)))
        conn.commit()
        nuevo_id = cur.lastrowid
    except Exception as e:
        conn.rollback()
        return jsonify({"error": str(e)}), 400
    finally:
        cur.close()
        conn.close()
    return jsonify({"mensaje": "Servicio creado", "id_servicio": nuevo_id}), 201
