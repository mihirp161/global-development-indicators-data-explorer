import * as d3 from 'd3';
import { ElementRef } from '@angular/core';
import { QueryResult } from '../models/query-result.model';
import {
  LineGraphData,
  LineGraphDataPoint,
  LineGraphCustomization,
} from '../models/line-graph-data.model';

export class LineGraph {
  private svg = this.graphContainer.nativeElement;
  private margin = { top: 20, right: 20, bottom: 30, left: 50 };
  private width: number;
  private height: number;

  private xScale = d3.scaleTime();
  private yScale = d3.scaleLinear();
  private xAxis!: d3.Axis<d3.NumberValue>;
  private yAxis!: d3.Axis<d3.NumberValue>;

  // private queryData!: QueryResult;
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
    this.svg = d3
      .select(this.graphContainer.nativeElement)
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
    this.createLabel(title, this.width / 2, -10, false); // title
    this.createLabel(
      x,
      this.width / 2,
      this.height + this.margin.bottom,
      false
    ); // x-axis
    this.createLabel(y, -this.height / 2, -40, true); // y-axis
  }

  private createLabel(title: string, x: number, y: number, rotate: boolean) {
    this.svg
      .append('text')
      .attr('transform', `${rotate ? 'rotate(-90)' : ''}`)
      .attr('x', x)
      .attr('y', y)
      .style('text-anchor', 'middle')
      .text(title);
  }

  private throwError(message: string, data: string): void {
    console.error(message);
    console.error(data);
  }

  setData(data: LineGraphData[]): void {
    const labels: string[] = [];

    data.forEach((graph: LineGraphData) => {
      // labels.push(graph.region);
      labels.push(graph.country);
      this.graphs.push(graph);

      graph.indicators.forEach(
        (indicator: { indicator: string; data: LineGraphDataPoint[] }) => {
          this.updateData(indicator.data);
          this.drawLine(indicator.data);
        }
      );
    });
    this.drawLegend(labels)
  }

  private updateDomain(data: LineGraphDataPoint[]): void {
    this.xScale.domain(d3.extent(data, (d) => d.year) as [Date, Date]);
    this.yScale.domain(d3.extent(data, (d) => d.value) as [number, number]);
  }

  private setScales(): void {
    this.xScale = d3.scaleTime().range([0, this.width]);
    this.yScale = d3.scaleLinear().range([this.height, 0]);

    if (this.graphData.length > 0) {
      this.updateDomain(this.graphData);
    }
  }

  private drawLine(data: LineGraphDataPoint[]): void {
    const lineGenerator = d3
      .line<LineGraphDataPoint>()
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
        .attr('y', (location += 20))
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
