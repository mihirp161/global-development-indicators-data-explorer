import db.data.queries as queries

class QueryManager:
    def __init__(self):
        self.queries = {}
        self.init_queries()

    def init_queries(self):
        query_ids = ['poverty', 'assistance', 'migration', 'aid', 'military', 'water', 'literacy', 'vaccination', 'workHours', 'numTuples', 'totalNumTuples', 'immigrants']
        self.init_query('totalNumTuples', queries.totalNumTuples)
        self.init_query('numTuples', queries.numTuples)
        self.init_query('poverty', queries.poverty)
        self.init_query('workHours', queries.workHours)

    def init_query(self, id, query):
        self.queries[id] = query

    def fetch_query(self, id):
        return self.queries[id]
