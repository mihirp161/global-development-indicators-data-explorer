export interface Region {
  regionName: string;
  countries: Country[];
}
export interface Country {
  countryName: string;
  indicators: Indicator[];
}
export interface Indicator {
  indicatorName: string;
  topic: string;
  unitsOfMeasure: string;
  data: Data[];
}
export interface Data {
  year: number;
  value: number;
}
export interface QueryResult {
  rows: QueryRow[];
} 
export interface QueryRow {
  region: string;
  country: string;
  indicator: string;
  topic: string;
  units: string;
  year: number;
  value: number;
}