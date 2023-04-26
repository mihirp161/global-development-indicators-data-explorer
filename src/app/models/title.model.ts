import { LineGraphData } from "./data.models";

export interface QueryTitle {
    id: string;
    title: string;
    indicator: string;
    colloquial: string;
}

export const queryTitles: QueryTitle[] = [
    {
        id: 'poverty',
        title: 'Poverty Rate',
        indicator: 'Poverty rate as a % of population',
        colloquial: `Poverty has been a global issue since the dawn of civilization, and it affects millions of people
        per year. In this query, our team extracted poverty data for each country, calculated the global
        average, and found the countries whose average was lower than the global average. Hovering
        over any of the lines in the table will display the country, the year, and the average poverty that
        year.
        Colloquial Query:
        For each year since 1960, how many countries have reported a poverty rate
        much worse than the global average was that year?`
    },
    {
        id: 'workHours',
        title: 'Work Hours',
        indicator: 'Average number of working hours per person per year',
        colloquial: `Based on research, a country's work hours have a direct correlation to its economic
        development. Our team calculated the weekly working hours per country and tried to find a
        correlation with the development score.
        Colloquial query:
        How has the overall development score changed since 1989 in the three
        regions that had the highest number of working hours per week at that
        time?`
    },
    {
        id: 'literacy',
        title: 'Literacy & Mental Health Change',
        indicator: 'Literacy Rate',
        colloquial: `Literacy is a very important aspect of development, and our team did not feel that our
        application would be complete without analyzing how literacy rates affected the global mind.
        Colloquial query:
        For each year since 1990, how does the change in mental health among the
        adult population in countries with high literacy rates compare to that in
        countries with lower or average literacy rates?`
    },
    {
        id: 'military',
        title: 'Regions with Most Remittances Paid',
        indicator: 'Regions with Most Remittances Paid',
        colloquial: 'Remittances are funds paid as aid from one country or entity to another. Our team wanted to know if the change in remittances paid by a country had any change in that country’s military expenditure. Our findings are given in the graph. Colloquial query: For each year from 1959 to 2019, how has military expenditure changed in the countries that most significantly reduced their remittances paid, as compared to those that increased their remittances paid?'
    },
    {
        id: 'immigrants',
        title: 'High Immigration Countries vs. Aid Received',
        indicator: 'High Immigration Countries vs. Aid Received',
        colloquial: `People migrate for many reasons, some of which include work, school, and health. However,
        many also migrate due to facing conflict and persecution, thus being termed refugees. Our team
        wanted to know if the change in refugee numbers allowed in a country after the attacks on 9/11
        had any change in that country’s military expenditure. Our findings are given in the graph.
        Colloquial query:
        For each year from 1959 to 2019, how has military expenditure changed in
        the countries that most significantly reduced their refugee numbers
        following 9/11, as compared to those that increased their refugee numbers`
    }
];

export interface Query {
    title: QueryTitle;
    // colloquial: string;
    indicators: string[];
    topics: [];
    data: LineGraphData[];
}