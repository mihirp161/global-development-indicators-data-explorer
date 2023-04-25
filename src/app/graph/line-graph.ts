import {
  select,
  scaleLinear,
  ScaleLinear,
  scaleOrdinal,
  ScaleOrdinal,
  line,
  Line,
  axisBottom,
  axisLeft,
  Axis,
  pointer,
  extent,
  format,
} from 'd3';
import * as d3ColorScale from 'd3-scale-chromatic';
import { ElementRef } from '@angular/core';
import {
  LineGraphData,
  LineGraphDataPoint,
} from '../models/line-graph-data.model';

export class LineGraph {
  private svg = this.graphContainer.nativeElement;
  private margin = { top: 20, right: 20, bottom: 30, left: 50 };
  private width: number;
  private height: number;

  private xScale: ScaleLinear<number, number> = scaleLinear();
  private yScale: ScaleLinear<number, number> = scaleLinear();
  private xAxis!: Axis<number | { valueOf(): number }>;
  private yAxis!: Axis<number | { valueOf(): number }>;
  private colorScale: ScaleOrdinal<string, string> = scaleOrdinal(
    d3ColorScale.schemeCategory10
  );


  private graphs: LineGraphData[] = [];

  private lineGenerator: Line<LineGraphDataPoint> = line<LineGraphDataPoint>()
    .x((d) => this.xScale(d.year))
    .y((d) => this.yScale(d.value));

  // -------------------------- INITIALIZATIONS --------------------------

  constructor(private graphContainer: ElementRef, title: string, indicator: string) {
    this.width = 960 - this.margin.left - this.margin.right;
    this.height = 500 - this.margin.top - this.margin.bottom;

    this.createSvg();
    this.xScale = scaleLinear().range([0, this.width]);
    this.yScale = scaleLinear().range([this.height, 0]);
    this.xAxis = axisBottom(this.xScale).tickFormat(format('d'));
    this.yAxis = axisLeft(this.yScale);
    this.createAxes();
    this.createLabels(title, 'Year', indicator);
  }

  private createSvg(): void {
    this.svg = select(this.graphContainer.nativeElement)
      .append('svg')
      .attr('width', this.width + this.margin.left + this.margin.right)
      .attr('height', this.height + this.margin.top + this.margin.bottom)
      .append('g')
      .attr('transform', `translate(${this.margin.left},${this.margin.top})`);
  }

  private createAxes(): void {
    this.svg
      .append('g')
      .attr('class', 'x-axis')
      .attr('transform', `translate(0,${this.height})`)
      .call(this.xAxis);

    this.svg.append('g').attr('class', 'y-axis').call(this.yAxis);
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
        .style('fill', this.colorScale(label));

      // draw text next to box
      legend
        .append('text')
        .attr('x', 24)
        .attr('y', location)
        .attr('dy', '.35em')
        .style('text-anchor', 'start')
        .style('font-family', 'sans-serif')
        .text(label);
    }
  }

  // -------------------------- DATA HANDLING --------------------------

  updateGraph(data: LineGraphDataPoint[], country: string): void {
    // console.log(country);
    // console.table(data);
    this.updateDomain(data);
    this.updateAxes();
    this.drawLine(data, country);
    // this.updateLines(data);
    this.updateAxes();
    this.addTooltip();
  }

  updateData(data: LineGraphData[]): void {
    // console.table(data);
    const labels: string[] = [];
    const graphData: LineGraphDataPoint[] = [];

    data.forEach((graph: LineGraphData) => {
      // labels.push(graph.region);
      labels.push(graph.country);
      this.graphs.push(graph);
      graph.indicators.forEach(
        (indicator: { indicator: string; data: LineGraphDataPoint[] }) => {
          graphData.push(...indicator.data);
          this.updateGraph(indicator.data, graph.country);
        }
      );
    });
    
    this.updateDomain(graphData);
    // this.drawLegend(labels);
  }

  private updateDomain(data: LineGraphDataPoint[]): void {
    this.xScale.domain(extent(data, (d) => d.year) as [number, number]);
    this.yScale.domain(extent(data, (d) => d.value) as [number, number]);
  }

  private drawLine(data: LineGraphDataPoint[], color: string): void {
    this.svg
      .append('path')
      .datum(data)
      .attr('class', 'line')
      .attr('id', color)
      .attr('d', this.lineGenerator)
      .style('fill', 'none')
      .style('stroke', this.colorScale(color))
      .style('stroke-width', '2');
  }

  private updateAxes(): void {
    this.svg.select('.x-axis').transition().duration(750).call(this.xAxis);
    this.svg.select('.y-axis').transition().duration(750).call(this.yAxis);
  }

  private addTooltip(): void {
    const tooltip = select('body')
      .append('div')
      .style("position", "absolute")
      .style("z-index", "10")
      .style("display", "none")
      .style("background", "#fff")

    this.svg
      .on('mouseover', (event: MouseEvent) => {
        // Handle mousemove event: show tooltip with relevant data
        const [x, y] = pointer(event);
        const mouseXValue = this.xScale.invert(x);
        const mouseYValue = this.yScale.invert(y);
        

        // get ID of the line that the mouse is hovering over
        const mouseOverID = document
          .elementsFromPoint(event.x, event.y)
          .filter((element) => {
            return element != null && element != undefined && element.tagName === 'path'
          })[0];
          
        const countryName = mouseOverID ? mouseOverID.id : 'N/A';

        tooltip
          .style('display', 'block')
          .style('left', `${event.pageX}px`)
          .style('top', `${event.pageY}px`)
          .html(`Country: ${countryName} <br/>
          Year: ${mouseXValue.toFixed(0)}<br/>Average work hours: ${mouseYValue.toFixed(2)}`);
      })
      .on('mouseout', () => {
        // Hide tooltip when the mouse leaves the SVG area
        tooltip.style('display', 'none');
      });
  }
}
