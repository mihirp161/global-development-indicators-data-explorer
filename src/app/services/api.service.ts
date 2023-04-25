import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable, of } from 'rxjs';
import { catchError } from 'rxjs/operators';

@Injectable({
  providedIn: 'root'
})
export class ApiService {
  private baseUrl = 'http://localhost:4201';
  public apiUrl = this.baseUrl + '/queries';
  private fallbackDataPath = 'assets/data/';

  constructor(private http: HttpClient) {}

  fetchNumTuples(): Observable<any> {
    return this.http.get(this.apiUrl + '/num_tuples');
  }

  fetchQueryData(queryName: string): Observable<any> {
    return this.http.get(`${this.apiUrl}/${queryName}`).pipe(
      catchError(() => {
        console.warn('API unavailable. Using local data instead.');
        return this.http.get(this.fallbackDataPath + 'mock_data.json');
      })
    );
  }
}
