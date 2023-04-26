import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable, throwError } from 'rxjs';
import { catchError, map } from 'rxjs/operators';

import { RawDataPoint, ApiResponse, LineGraphDataPoint, LineGraphData, Query } from '../models/data.models';
import { DataValidationService } from './data-validation.service';
import { ApiService } from './api.service';

@Injectable({
  providedIn: 'root',
})
export class DataService {
  constructor(
    private http: HttpClient,
    private dataValidationService: DataValidationService,
    private apiService: ApiService
  ) {}
  
  private static transformData(data: any, id: string): Query {
    if (data == undefined || !data.length) throw Error('No data returned from API.');
    // const uniqueIndicators = new Set<string>();
    // const uniqueTopics = new Set<string>();
    const lineGraphDataMap = new Map<string, LineGraphData>();

    data.forEach((point: any) => {
      // uniqueIndicators.add(point[1]);
      // uniqueTopics.add(point[2]);

      if (!lineGraphDataMap.has(point[0]))
        lineGraphDataMap.set(point[0], { region: point[0], data: [] });
        
      const lineGraphData = lineGraphDataMap.get(point[0]) as LineGraphData;
      if (lineGraphData) {
        lineGraphData.data.push({
          year: point[1],
          value: point[2],
        });
        lineGraphDataMap.set(point[0], lineGraphData);
      }
    });

    // console.table(Array.from(lineGraphDataMap.values()));
    
    return {
      id: id,
      // indicators: Array.from(uniqueIndicators),
      // topics: Array.from(uniqueTopics),
      data: Array.from(lineGraphDataMap.values()),
    };
  }

  public getNumTuples(): Observable<number> {
    return this.apiService.fetchNumTuples();
  }

  public getQueryData(id: string): Observable<Query> {
    console.info(`Fetching data for query: ${id}...`);
    return this.apiService.fetchQueryData(id).pipe(
      catchError((error) => {
        console.error('Error fetching data:', error);
        return throwError('Error fetching data');
      }),
      map((response: any) => {
        // console.table(response);

        console.info('Data received. Validating data...');

        if (!this.dataValidationService.validateData(response))
          throw new Error('Invalid data format');

        console.info('Data validated. Transforming data...');

        return DataService.transformData(response, id);
      })
    );
  }
}