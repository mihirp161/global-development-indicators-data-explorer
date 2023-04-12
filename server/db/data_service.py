# Runs queries injected from elsewhere and returns data for routing to front-end
import re

class DataService:
    def __init__(self, cursor,
                 queries_file='server/db/data/queries.sql'):
        self.cursor = cursor
        self.queries_file = queries_file

    def fetch_query(self, query_name, query_type):
        query_variable_name = f'{query_name}_query_{query_type}'
        with open(self.queries_file, 'r') as file:
            file_content = file.read()

        pattern = query_variable_name + r'\s*=[\s\n]*((.|\n|\s)*?);$'
        query_match = re.search(pattern, file_content, re.MULTILINE)

        if query_match:
            return query_match.group(1)
        else:
            raise ValueError(f'Query variable {query_variable_name} not found in {self.queries_file}')

    def fetch_data(self, query_name, type):
        query = self.fetch_query(query_name, type)
        if type == 'map':
            return self.fetch_map_data(query, self.cursor)
        else:
            return self.fetch_graph_data(query, self.cursor)

    def fetch_graph_data(self, query, cursor):
        cursor.execute(query)
        result = cursor.fetchall()
        return [{'year': row[0], 'count': row[1]} for row in result]

    def fetch_map_data(self, query, cursor):
        cursor.execute(query)
        return cursor.fetchall()
    