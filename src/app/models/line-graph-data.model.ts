export interface LineGraphDataPoint {
  year: number;
  value: number;
}
export interface LineGraphData {
  region: string;
  country: string;
  indicators: [
    {
      indicator: string;
      data: LineGraphDataPoint[];
    }
  ];
}
