import * as d3 from 'd3';
import { ElementRef } from '@angular/core';
import { QueryResultData } from '../models/query-result.model';
import { Region, Country, DevelopmentIndicator } from '../models/schema.model';

export interface LineGraphDataPoint {
  year: Date;
  value: number;
}
interface LineGraphData {
  region: string;
  country: string;
  indicators: {
    indicator: string,
    data: LineGraphDataPoint[];
  };
}
interface LineGraphCustomization {
  font: string;
  lineColor: string;
  axisColor: string;
  tickColor: string;
}

export class LineGraph {
  private svg = this.graphContainer.nativeElement;
  private margin = { top: 20, right: 20, bottom: 30, left: 50 };
  private width: number;
  private height: number;

  private xScale = d3.scaleTime();
  private yScale = d3.scaleLinear();
  private xAxis!: d3.Axis<d3.NumberValue>;
  private yAxis!: d3.Axis<d3.NumberValue>;

  // private queryData!: QueryResultData;
  private graphs: LineGraphData[] = [];
  private graphData: LineGraphDataPoint[] = [];
  private customization: LineGraphCustomization;

  constructor(
    private graphContainer: ElementRef,
    customization?: LineGraphCustomization
  ) {
    this.width = 960 - this.margin.left - this.margin.right;
    this.height = 500 - this.margin.top - this.margin.bottom;
    this.customization = customization || {
      font: 'sans-serif',
      lineColor: 'steelblue',
      axisColor: 'black',
      tickColor: 'black',
    };
    
    this.createSvg();
    this.initializeAxes();
    this.createAxes();
  }

  private createSvg(): void {
    this.svg = d3.select(this.graphContainer.nativeElement)
      .append('svg')
      .attr('width', this.width + this.margin.left + this.margin.right)
      .attr('height', this.height + this.margin.top + this.margin.bottom)
      .append('g')
      .attr('transform', `translate(${this.margin.left},${this.margin.top})`);
  }

  private initializeAxes(): void {
    this.setScales();
    
    this.xAxis = d3.axisBottom(this.xScale);
    this.yAxis = d3.axisLeft(this.yScale);
  }

  private createAxes(): void {
    this.svg
      .append('g')
      .attr('class', 'x-axis')
      .attr('transform', `translate(0,${this.height})`)
      .call(this.xAxis);

    this.svg.append('g').attr('class', 'y-axis').call(this.yAxis);

    this.createLabels('Poverty Rate', 'Year', 'Poverty Rate');
  }

  private createLabels(title: string, x: string, y: string): void {
    // title
    this.svg
      .append('text')
      .attr('x', this.width / 2)
      .attr('y', -10)
      .style('text-anchor', 'middle')
      .text(title);

    // x-axis label
    this.svg
    .append('text')
    .attr('x', this.width / 2)
    .attr('y', this.height + this.margin.bottom)
    .style('text-anchor', 'middle')
    .text(x);

    // y-axis label
    this.svg
      .append('text')
      .attr('transform', 'rotate(-90)')
      .attr('x', 0 - this.height / 2)
      .attr('y', -40)
      .attr('dy', '.71em')
      .style('text-anchor', 'middle')
      .text(y);
  }
  private throwError(message: string, data: string): void {
    console.error(message);
    console.error(data);
  }

  setData(data: QueryResultData): void {
    if (!data) {
      this.throwError('No data provided', JSON.stringify(data));
      if (!Array.isArray(data)) {
        this.throwError('Invalid data format', JSON.stringify(data));
        return;
      }
    }
    const labels: string[] = [];
    
    data.regions.forEach((region) => {
        for (let country of region.countries) {
          labels.push(country.countryName);
          for (let indicator of country.indicators) {
            this.graphs.push({
              region: region.regionName,
              country: country.countryName,
              indicators: {
                indicator: indicator.indicatorName,
                data: indicator.data.map((d) => {
                  return {
                    year: new Date(d.year, 0, 1),
                    value: d.value,
                  } as LineGraphDataPoint;
                }),
              }})
            }}
          
          });
    
    for (let graph of this.graphs) {
      this.updateData(graph.indicators.data);
      this.drawLine(graph.indicators.data);
    }
    this.drawLegend(labels)
  }

  private validateData(data: LineGraphDataPoint[]): boolean {
    let valid = true;
    data.forEach((d, i) => {
      if (!(d.year instanceof Date) || typeof d.value !== 'number') {
        console.error(`Invalid data format at index ${i}`);
        valid = false;
      }
    });
    return valid;
  }

  private updateDomain(data: LineGraphDataPoint[]): void {
    this.xScale.domain(d3.extent(data, d => d.year) as [Date, Date]);
    this.yScale.domain(d3.extent(data, d => d.value) as [number, number]);
  }
  

  private setScales(): void {
    this.xScale = d3.scaleTime().range([0, this.width]);
    this.yScale = d3.scaleLinear().range([this.height, 0]);
  
    if (this.graphData.length > 0) {
      this.updateDomain(this.graphData);
    }
  }

  private drawLine(data: LineGraphDataPoint[]): void {
    const lineGenerator = d3.line<LineGraphDataPoint>()
      .x((d) => this.xScale(d.year))
      .y((d) => this.yScale(d.value));

    this.svg
      .append('path')
      .datum(data)
      .attr('class', 'line')
      .attr('d', lineGenerator)
      .style('fill', 'none')
      .style('stroke', this.customization.lineColor)
      .style('stroke-width', '2');
  }

  updateData(data: LineGraphDataPoint[]): void {
    if (!this.validateData(data)) {
      console.error('Invalid data provided');
      return;
    }
    
    this.graphData = data;
    this.updateDomain(data);

    this.svg.select('.x-axis').transition().duration(750).call(this.xAxis);
    this.svg.select('.y-axis').transition().duration(750).call(this.yAxis);
  }

  setCustomization(customization: LineGraphCustomization): void {
    this.customization = customization;

    this.svg.selectAll('text').style('font-family', this.customization.font);
    this.svg.selectAll('.line').style('stroke', this.customization.lineColor);

    this.svg
      .selectAll('.x-axis, .y-axis')
      .style('stroke', this.customization.axisColor);

    this.svg
      .selectAll('.x-axis .tick, .y-axis .tick')
      .style('stroke', this.customization.tickColor);
  }

  drawLegend(labels: string[]): void {
    const legend = this.svg
      .append('g')
      .attr('class', 'legend')
      .attr('transform', `translate(${this.width - 100}, 0)`);



    let location = 0;

    for (let label of labels) {
      // draw box labelling line color
      legend
      .append('rect')
      .attr('x', 0)
      .attr('y', location += 20)
      .attr('width', 18)
      .attr('height', 18)
      .style('fill', this.customization.lineColor);


      // draw text next to box
      legend
        .append('text')
        .attr('x', 24)
        .attr('y', location)
        .attr('dy', '.35em')
        .style('text-anchor', 'start')
        .style('font-family', this.customization.font)
        .text(label);
    }
  }
}
