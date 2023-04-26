// data.models.ts
export interface RawDataPoint {
    REGION: string;
    INDICATOR: string;
    TOPIC: string;
    YEAR: number;
    VALUE: number;
  }
  
  export interface LineGraphDataPoint {
    year: number;
    value: number;
  }
  
  export interface LineGraphData {
    region: string;
    data: LineGraphDataPoint[];
  }
  
  export interface Query {
    id: string;
    // indicators: string[];
    // topics: string[];
    data: LineGraphData[];
  }

export interface ApiResponse {
  data: RawDataPoint[];
}
