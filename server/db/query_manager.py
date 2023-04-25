class QueryManager:
    def __init__(self, queries_file='server/db/data/queries.sql'):
        self.queries_file = queries_file
        self.queries = self._load_queries()

    def _load_queries(self):
        queries = {}
        with open(self.queries_file, 'r') as f:
            lines = f.readlines()
            current_id = None
            current_query = []
            for line in lines:
                if line.startswith('--'):
                    if current_id:
                        queries[current_id] = ' '.join(current_query)
                    current_id = line.strip().lstrip('--').strip()
                    current_query = []
                else:
                    current_query.append(line.strip())
            if current_id:
                queries[current_id] = ' '.join(current_query)
        return queries

    def fetch_query(self, id):
        if id in self.queries:
            # print(self.queries[id])
            return self.queries[id]
        else:
            raise ValueError(f"Invalid query ID: {id}")
