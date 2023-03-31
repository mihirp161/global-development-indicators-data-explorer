import * as d3 from 'd3';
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

  private xScale = d3.scaleLinear();
  private yScale = d3.scaleLinear();
  private xAxis!: d3.Axis<d3.NumberValue>;
  private yAxis!: d3.Axis<d3.NumberValue>;

  private data: LineGraphData[] = [];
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

  setData(data: LineGraphData[]): void {
    if (!data || !Array.isArray(data) || data.length === 0)
      console.error('Invalid data provided');
    else {
      this.updateData(data);
      this.drawLine(data);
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
    this.xScale.domain(d3.extent(data, d => d.year) as [number, number]);
    this.yScale.domain(d3.extent(data, d => d.value) as [number, number]);
  }
  

  private setScales(): void {
    this.xScale = d3.scaleLinear().range([0, this.width]);
    this.yScale = d3.scaleLinear().range([this.height, 0]);
  
    if (this.data.length > 0) {
      this.updateDomain(this.data);
    }
  }

  private drawLine(data: LineGraphData[]): void {
    const lineGenerator = d3.line<LineGraphData>()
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

  updateData(data: LineGraphData[]): void {
    if (!this.validateData(data)) {
      console.error('Invalid data provided');
      return;
    }
    
    this.data = data;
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
}
