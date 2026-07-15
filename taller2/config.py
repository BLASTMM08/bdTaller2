import os
from dotenv import load_dotenv

load_dotenv()

class Config:
    DB_HOST = os.getenv("DB_HOST", "127.0.0.1")
    DB_PORT = int(os.getenv("DB_PORT", 3307))
    DB_USER = os.getenv("DB_USER", "dba_parcial")
    DB_PASSWORD = os.getenv("DB_PASSWORD", "Dba123*")
    DB_NAME = os.getenv("DB_NAME", "servicios_digitales")
    API_PORT = int(os.getenv("API_PORT", 5000))
