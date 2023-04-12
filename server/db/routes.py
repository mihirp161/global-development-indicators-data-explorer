from flask import jsonify
from flask_restful import Api, Resource


def setup_routes(app, data_service):
    global DataService
    DataService = data_service
    api = Api(app, "/api")
    api.add_resource(PovertyData, '/poverty/<type>')
    api.add_resource(Test, '/test')

class PovertyData(Resource):
    def get(self, type):
        response = DataService.fetch_data("poverty", type)
        return jsonify(response)

class Test(Resource):
    def get(self):
        response = DataService.fetch_data("test", "test")
        return jsonify(response)
    
