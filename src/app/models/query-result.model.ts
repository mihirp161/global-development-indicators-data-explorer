export interface QueryResultData {
  regions: [
    {
      regionName: string;
      countries: [
        {
          countryName: string;
          indicators: [
            {
              indicatorName: string;
              topic: string;
              unitsOfMeasure: string;
              data: [
                {
                  year: number;
                  value: number;
                }
              ];
            }
          ];
        }
      ];
    }
  ];
}
