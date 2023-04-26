import { LineGraphData } from "./data.models";

export interface QueryTitle {
    id: string;
    title: string;
    indicator: string;
}

export const queryTitles: QueryTitle[] = [
    {
        id: 'poverty',
        title: 'Poverty Rate',
        indicator: 'Poverty rate as a % of population'
    },
    {
        id: 'workHours',
        title: 'Work Hours',
        indicator: 'Average number of working hours per person per year'
    },
    {
        id: 'literacy',
        title: 'Literacy Rate',
        indicator: 'Literacy rate as a % of population'
    },
    {
        id: 'vaccination',
        title: 'Vaccination Rate',
        indicator: 'Vaccination rate as a % of population'
    },
    {
        id: 'migration',
        title: 'Migration Rate',
        indicator: 'Number of refugees accepted'
    }
];

export interface Query {
    title: QueryTitle;
    // colloquial: string;
    indicators: string[];
    topics: [];
    data: LineGraphData[];
}