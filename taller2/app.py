from flask import Flask, jsonify
from flask_cors import CORS
from config import Config
from routes.usuarios import usuarios_bp
from routes.servicios import servicios_bp
from routes.contrataciones import contrataciones_bp

def create_app():
    app = Flask(__name__)
    CORS(app)

    app.register_blueprint(usuarios_bp, url_prefix="/api/usuarios")
    app.register_blueprint(servicios_bp, url_prefix="/api/servicios")
    app.register_blueprint(contrataciones_bp, url_prefix="/api/contrataciones")

    @app.get("/api/health")
    def health():
        return jsonify({"status": "ok", "servicio": "API servicios_digitales"})

    @app.errorhandler(404)
    def not_found(_):
        return jsonify({"error": "Recurso no encontrado"}), 404

    @app.errorhandler(500)
    def server_error(_):
        return jsonify({"error": "Error interno del servidor"}), 500

    return app

if __name__ == "__main__":
    create_app().run(host="0.0.0.0", port=Config.API_PORT, debug=True)
