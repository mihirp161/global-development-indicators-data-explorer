export interface Region {
    regionName: string;
    countries: Country[];
}

export interface Country {
    countryName: string;
    developmentIndicators: DevelopmentIndicator[];
}

export interface DevelopmentIndicator {
    year: number;
    indicatorName: string;
    topic: string;
    unitsOfMeasure: string;
    value: number;
}

    