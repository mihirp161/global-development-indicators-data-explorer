import { Injectable } from '@angular/core';
import {
  QueryResult,
  Region,
  Country,
  Indicator,
  Data,
} from '../models/query-result.model';
import {
  LineGraphData,
  LineGraphDataPoint,
} from '../models/line-graph-data.model';

@Injectable({
  providedIn: 'root',
})
export class DataValidationService {
  throwError(message: string, data: string): void {
    console.error(message);
    console.error(data);
  }

  validateQueryData(queryData: QueryResult): LineGraphData[] {
    const validatedQueries: QueryResult[] = [];
    const graphs: LineGraphData[] = [];

    if (!queryData) {
      this.throwError('No data provided', JSON.stringify(queryData));
      if (!Array.isArray(queryData)) {
        this.throwError('Invalid data format', JSON.stringify(queryData));
        throw new Error('Invalid data format');
      }
    }

    queryData.regions.forEach((region: Region) => {
      for (let country of region.countries) {
        for (let indicator of country.indicators) {
          graphs.push({
            region: region.regionName,
            country: country.countryName,
            indicators: [{
              indicator: indicator.indicatorName,
              data: indicator.data.map((d) => {
                return {
                  year: new Date(d.year, 0, 1),
                  value: d.value,
                } as LineGraphDataPoint;
              }),
            }],
          });
        }
      }
    });

    return graphs;
  }
}
