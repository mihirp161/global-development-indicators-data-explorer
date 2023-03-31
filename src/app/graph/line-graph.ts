import {
  select,
  Selection,
  ScaleTime,
  ScaleLinear,
  axisBottom,
  axisLeft,
  line,
  scaleTime,
  scaleLinear,
  extent,
  max,
  bisector,
} from 'd3';
import { ElementRef } from '@angular/core';

export interface LineGraphData {
  year: number;
  value: number;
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

  private x!: ScaleTime<number, number>;
  private y!: ScaleLinear<number, number>;
  private xAxis: any;
  private yAxis: any;

  private data!: LineGraphData[];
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
    this.svg = select(this.graphContainer.nativeElement)
      .append('svg')
      .attr('width', this.width + this.margin.left + this.margin.right)
      .attr('height', this.height + this.margin.top + this.margin.bottom)
      .append('g')
      .attr('transform', `translate(${this.margin.left},${this.margin.top})`);
  }

  private initializeAxes(): void {
    this.x = scaleTime().range([0, this.width]);
    this.y = scaleLinear().range([this.height, 0]);
    this.xAxis = axisBottom(this.x);
    this.yAxis = axisLeft(this.y);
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

  setData(data: LineGraphData[]): void {
    if (!data || !Array.isArray(data) || data.length === 0) {
      console.error('Invalid data provided');
    } else if (this.validateData(data)) {
      this.updateData(data);
      this.drawLine();
    }
  }

  private validateData(data: LineGraphData[]): boolean {
    let valid = true;
    data.forEach((d, i) => {
      if (typeof d.year !== 'number' || typeof d.value !== 'number') {
        console.error(`Invalid data format at index ${i}`);
        valid = false;
      }
    });
    return valid;
  }

  private updateDomain(data: LineGraphData[]): void {
    this.x.domain(extent(data, d => d.year) as [number, number]);
    this.y.domain([0, max(data, d => d.value) as number])
  }
  private updateScales(data: LineGraphData[]): void {
    this.xAxis = scaleLinear()
      .domain(extent(data, d => d.year) as [number, number])
      .range([0, this.width]);

    this.yAxis = scaleLinear()
      .domain([0, max(data, d => d.value) as number])
      .range([this.height, 0]);
  }

  private drawLine(): void {
    const lineGenerator = line<LineGraphData>()
      .x((d) => this.x(d.year))
      .y((d) => this.y(d.value));

    this.svg
      .append('path')
      .datum(this.data)
      .attr('class', 'line')
      .attr('d', lineGenerator)
      .style('fill', 'none')
      .style('stroke', this.customization.lineColor)
      .style('stroke-width', '2px');
  }

  updateData(data: LineGraphData[]): void {
    this.validateData(data);
    this.data = data;
    this.updateDomain(this.data);
    this.updateScales(this.data);

    this.svg.select('.x-axis').transition().duration(750).call(this.xAxis);

    this.svg.select('.y-axis').transition().duration(750).call(this.yAxis);

    this.drawLine();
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
}
