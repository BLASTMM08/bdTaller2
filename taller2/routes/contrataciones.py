from flask import Blueprint, request, jsonify
from db import get_connection

contrataciones_bp = Blueprint("contrataciones", __name__)

@contrataciones_bp.get("")
def listar_contrataciones():
    conn = get_connection()
    cur = conn.cursor(dictionary=True)
    cur.execute("""
        SELECT c.id_contratacion,
               CONCAT(u.nombre, ' ', u.apellido) AS cliente,
               s.nombre AS servicio,
               c.estado,
               c.fecha_inicio
        FROM contratacion c
        JOIN usuario  u ON u.id_usuario  = c.id_usuario
        JOIN servicio s ON s.id_servicio = c.id_servicio
        ORDER BY c.id_contratacion
    """)
    datos = cur.fetchall()
    for row in datos:
        if row.get("fecha_inicio"):
            row["fecha_inicio"] = row["fecha_inicio"].isoformat()
    cur.close()
    conn.close()
    return jsonify(datos), 200

@contrataciones_bp.post("")
def crear_contratacion():
    data = request.get_json(silent=True) or {}
    for c in ("id_usuario", "id_servicio", "fecha_inicio"):
        if c not in data:
            return jsonify({"error": f"Falta el campo {c}"}), 400
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute("""
            INSERT INTO contratacion (id_usuario, id_servicio, fecha_inicio, fecha_fin, estado)
            VALUES (%s, %s, %s, %s, %s)
        """, (data["id_usuario"], data["id_servicio"], data["fecha_inicio"],
              data.get("fecha_fin"), data.get("estado", "ACTIVA")))
        conn.commit()
        nuevo_id = cur.lastrowid
    except Exception as e:
        conn.rollback()
        return jsonify({"error": str(e)}), 400
    finally:
        cur.close()
        conn.close()
    return jsonify({"mensaje": "Contratación creada", "id_contratacion": nuevo_id}), 201
