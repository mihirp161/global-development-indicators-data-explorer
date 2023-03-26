export interface QueryParams {
    timeRange: { start: number; end: number };
    regionOrCountry: 'region' | 'country';
    variable: string;
  }
  
  export interface GraphDataPoint {
    year: number;
    value: number;
  }
  
  export interface MapDataPoint {
    countryId: number;
    value: number;
  }
  