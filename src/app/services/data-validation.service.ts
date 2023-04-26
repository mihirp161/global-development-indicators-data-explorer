import { Injectable } from '@angular/core';
import { RawDataPoint } from '../models/data.models';

@Injectable({
  providedIn: 'root',
})
export class DataValidationService {
  public validateData(data: any): boolean {
    if (data == undefined || !data.length) return false;
    return data.every(
      (point: any) =>
        typeof point[0] === 'string' &&
        //typeof point[1] === 'string' &&
        //typeof point[2] === 'string' &&
        typeof point[1] === 'number' &&
        typeof point[2] === 'number'
    );
  }
}
