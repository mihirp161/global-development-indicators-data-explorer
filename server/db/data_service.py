import oracledb
from db.query_manager import QueryManager


class DataService:
    def __init__(self, db_manager):
        self.query_manager = QueryManager()
        self.db_manager = db_manager

    def fetch_data(self, query_name, type):
        query = self.query_manager.fetch_query(query_name)
        if (query == ValueError):
            return
        
        query = query.split(";")[0].upper()
        
        cursor = self.db_manager.get_cursor()
        cursor.execute(query)
        result = cursor.fetchall()
        cursor.close()

        # if (query_name != "numTuples"):
        #     query = self.validate_data(query)

        return result

    def test_connection(self):
        return self.db_manager.test_connection()
    #     if type == 'map':
    #         return self.fetch_map_data(query, self.cursor)
    #     else:
    #         return self.fetch_graph_data(query, self.cursor)

    # def fetch_graph_data(self, query, cursor):
    #     cursor.execute(query)
    #     result = cursor.fetchall()
    #     return [{'year': row[0], 'count': row[1]} for row in result]

    # def fetch_map_data(self, query, cursor):
    #     cursor.execute(query)
    #     return cursor.fetchall()
       
       
    # def validate_data(self, result):
    #     try:
    #         for row in result:
    #             if len(row) != 8:
    #                 raise ValueError("Invalid data format")

    #             _, region_name, country_name, indicator_name, topic, units_of_measure, year, value = row

    #             if not isinstance(region_name, str) or not isinstance(country_name, str) or not isinstance(indicator_name, str) or not isinstance(topic, str) or not isinstance(units_of_measure, str):
    #                 raise ValueError("Invalid data format")

    #             if not isinstance(year, int) or not isinstance(value, (float, int)):
    #                 raise ValueError("Invalid data format")

    #         return result

    #     except Exception as e:
    #         raise ValueError(f"Data validation failed: {str(e)}")