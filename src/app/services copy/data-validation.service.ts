import { Injectable } from '@angular/core';
import {
  LineGraphData,
  LineGraphDataPoint,
} from '../models/line-graph-data.model';

@Injectable({
  providedIn: 'root',
})
export class DataValidationService {
  constructor() {}

  // Convert the input data format to the output data format
  public validateQueryData(inputData: any): LineGraphData[] {
    const outputDataMap: Map<string, LineGraphData> = new Map();

    inputData.forEach((item: any) => {
      const value: number = item[6] as number;

      if (value === null || value === undefined || value === 0) return;
      
      const year: number = item[5] as number;
      const region: string = item[0] as string;
      const country: string = item[1] as string;
      const indicator: string = item[2] as string;

      const key = `${country}`;
      let lineGraphData = outputDataMap.get(key) as LineGraphData;

      if (!lineGraphData) {
        lineGraphData = {
          region,
          country,
          indicators: [
            {
              indicator,
              data: [
                {
                  year,
                  value,
                }
              ],
            },
          ],
        };
        outputDataMap.set(key, lineGraphData);
      }

      lineGraphData.indicators[0].data.push({
        year,
        value,
      });
    });
    // sort array by year
    // outputDataMap.forEach((value: LineGraphData) => {
    //   value.indicators[0].data.sort((a: LineGraphDataPoint, b: LineGraphDataPoint) => {
    //     return a.year - b.year;
    //   });
    // })
    return Array.from(outputDataMap.values());
  }
}
