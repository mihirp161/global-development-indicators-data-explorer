export interface GeoJsonData {
  type: string;
  features: Feature[];
}

export interface Feature {
  type: string;
  properties: {
    name: string;
    avg_poverty_rate: number;
    global_avg_poverty_rate: number;
    timeframe: string;
  };
  geometry: {
    type: string;
    coordinates: number[][][];
  };
}