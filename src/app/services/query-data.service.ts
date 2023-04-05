import { BehaviorSubject } from 'rxjs';
import { Injectable } from '@angular/core';
import { ApiService } from './api.service';
import { DataValidationService } from './data-validation.service';
import { QueryResult } from '../models/query-result.model';
import { LineGraphData } from '../models/line-graph-data.model';

@Injectable({
  providedIn: 'root'
})
export class QueryDataService {
  private _queries = new BehaviorSubject<LineGraphData[]>([]);

  constructor(
    private apiService: ApiService,
    private dataValidationService: DataValidationService
  ) {
    this.loadQueries();
  }

  get queries() {
    return this._queries.asObservable();
  }

  loadQueries() {
    this.apiService.fetchQueries().subscribe((data) => {
      const validatedGraphs = this.dataValidationService.validateQueryData(data);
      this._queries.next(validatedGraphs);
    });
  }
}
