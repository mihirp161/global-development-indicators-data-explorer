export interface LineGraphDataPoint {
  year: Date;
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
export interface LineGraphCustomization {
  font: string;
  lineColor: string;
  axisColor: string;
  tickColor: string;
}
