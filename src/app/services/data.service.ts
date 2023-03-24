import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { QueryParams } from '../shared/models';

@Injectable({
  providedIn: 'root',
})
export class DataService {
  private apiUrl = 'http://localhost:5000/api/query';

  constructor(private http: HttpClient) {}

  queryData(queryParams: QueryParams): Observable<any> {
    return this.http.post<any>(this.apiUrl, queryParams);
  }
}
