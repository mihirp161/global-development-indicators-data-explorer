import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { QueryResult } from '../models/query-result.model';

@Injectable({
  providedIn: 'root'
})
export class DataService {
  private baseUrl = 'http://localhost:4201/queries';

  constructor(private http: HttpClient) {}

  getQueryData(query: string): Observable<QueryResult[]> {
    return this.http.get<QueryResult[]>(`${this.baseUrl}/${query}`);
  }
}