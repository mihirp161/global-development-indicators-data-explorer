import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable, of } from 'rxjs';
import { catchError, tap } from 'rxjs/operators';

@Injectable({
  providedIn: 'root'
})
export class ApiService {
  private baseUrl = 'http://localhost:4201';
  public apiUrl = this.baseUrl + '/queries';
  private fallbackDataPath = 'assets/data/';
  cache: any;

  constructor(private http: HttpClient) {}

  fetchNumTuples(): Observable<any> {
    return this.http.get(this.apiUrl + '/totalNumTuples').pipe(
      tap((data) => {
        console.info('Data retrieved successfully.');
      }),
      catchError(() => {
        console.warn('API unavailable. Check your connection to the VPN.');
        return this.http.get(this.fallbackDataPath + 'mock_num.json');
      })
    );
  }

  fetchQueryData(queryName: string): Observable<any> {
    // check if the data is already in the cache
    if (this.cache && this.cache.has(queryName)) {
      console.warn('Using cached data.');
      return of(this.cache.get(queryName));
    }
    return this.http.get(`${this.apiUrl}/${queryName}`).pipe(
      tap((data) => {
        if (!this.cache) {
          this.cache = new Map();
        }
        this.cache.set(queryName, data);
        console.info('Data retrieved successfully and cached.');
      }),
      catchError(() => {
        console.warn('API unavailable. Check your connection to the VPN. Using mock data.');
        return this.http.get(this.fallbackDataPath + 'mock_data.json');
      })      
    );
  }
}
