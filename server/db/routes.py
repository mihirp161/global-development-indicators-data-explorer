from flask import Flask, jsonify
from flask_restful import Api, Resource

def setup_routes(app, data_service):
    global DataService
    DataService = data_service
    api = Api(app)
    api.add_resource(QueryData, '/queries/<string:id>')
    api.add_resource(Queries, '/queries')

class QueryData(Resource):
    def get(self, id):
        print(f"Querying data for {id}...")
        if id not in ['poverty', 'assistance', 'migration', 'aid', 'military', 'water', 'literacy', 'vaccination', 'workHours', 'numTuples', 'totalNumTuples', 'immigrants']:
            return jsonify({"error": "Invalid ID"})
        response = DataService.fetch_data(id)
        print(f"Data received. Sending response...")
        return jsonify(response)

class Queries(Resource):
    def get(self):
        print(f"Testing connection...")
        response = DataService.test_connection()
        return jsonify(response)