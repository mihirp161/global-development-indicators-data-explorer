import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { GeoJsonData } from '../models/geojson-data.model';
import { QueryResult } from '../models/query-result.model';

@Injectable({
  providedIn: 'root'
})
export class DataService {
  private baseUrl = 'http://localhost:4201/queries';

  constructor(private http: HttpClient) {}

  getTestData(): Observable<any> {
      return this.http.get<{ count: number; year: number }[]>(`${this.baseUrl}/test`);
  }

  getPovertyData(type: string): Observable<{ count: number; year: number }[]> {
    if (type === 'map')
      return this.http.get<{ count: number; year: number }[]>(`${this.baseUrl}/poverty/map`);
    else
      return this.http.get<{ count: number; year: number }[]>(`${this.baseUrl}/poverty/graph`);
  }
  getGeoJsonData(): Observable<GeoJsonData> {
    const dataUrl = "assets/data/countries.geojson"
    return this.http.get<GeoJsonData>(dataUrl);
  }
  getQueryData(query: string): Observable<QueryResult[]> {
    return this.http.get<QueryResult[]>(`${this.baseUrl}/${query}`);
  }
}