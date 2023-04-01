from flask import Flask
from flask_cors import CORS
from db.routes import setup_routes
from db.data_manager import DataManager
from db.database_manager import DatabaseManager
from db.data_service import DataService

app = Flask(__name__)
cors = CORS(app, resources={r"/api/*": {"origins": "*"}})

db_manager = DatabaseManager()
data_manager = DataManager(db_manager.get_cursor())
data_service = DataService(db_manager.get_cursor())

setup_routes(app, data_service)

if __name__ == "__main__":
    app.run(debug=True)
