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
  Query,
} from '../models/data.models';

export class LineGraph {
  private svg: any; // Changed from 'any' to 'd3.Selection<SVGSVGElement, unknown, null, undefined>'
  private readonly margin = { top: 20, right: 20, bottom: 30, left: 50 };
  private readonly width: number;
  private readonly height: number;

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

  constructor(
    private readonly graphContainer: ElementRef,
    private readonly title: string,
    private readonly indicator: string
  ) {
    this.width = 960 - this.margin.left - this.margin.right;
    this.height = 500 - this.margin.top - this.margin.bottom;

    this.init();
  }

  private init(): void {
    this.createSvg();
    this.initScales();
    this.initAxes();
    this.createLabels(this.title, 'Year', this.indicator);
  }

  private createSvg(): void {
    this.svg = select(this.graphContainer.nativeElement)
      .append('svg')
      .attr('width', this.width + this.margin.left + this.margin.right)
      .attr('height', this.height + this.margin.top + this.margin.bottom)
      .append('g')
      .attr('transform', `translate(${this.margin.left},${this.margin.top})`);
  }

  private initScales(): void {
    this.xScale = scaleLinear().range([0, this.width]);
    this.yScale = scaleLinear().range([this.height, 0]);
  }

  private initAxes(): void {
    this.xAxis = axisBottom(this.xScale).tickFormat(format('d'));
    this.yAxis = axisLeft(this.yScale);
    this.createAxes();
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

  private createLabel(
    title: string,
    x: number,
    y: number,
    rotate: boolean
  ): void {
    this.svg
      .append('text')
      .attr('transform', `${rotate ? 'rotate(-90)' : ''}`)
      .attr('x', x)
      .attr('y', y)
      .style('text-anchor', 'middle')
      .text(title);
  }

  updateGraph(data: LineGraphDataPoint[], region: string): void {
    this.updateDomain(data);
    this.updateAxes();
    this.drawLine(data, region);
    this.addTooltip();
  }

  private updateDomain(data: LineGraphDataPoint[]): void {
    if (data.length > 0) {
      this.xScale.domain(extent(data, (d) => d.year) as [number, number]);
      this.yScale.domain(extent(data, (d) => d.value) as [number, number]);
    }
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

  updateData(graphs: Query): void {
    const allGraphData: LineGraphDataPoint[] = [];
    if (graphs == undefined || graphs.data.length == 0) {
      console.error('No data to update graph with');
      return;
    }
    graphs.data.forEach((graph: LineGraphData) => {
      
    const graphData: LineGraphDataPoint[] = [];
      this.graphs.push(graph);
      graphData.push(...graph.data);
      allGraphData.push(...graph.data);
      this.updateGraph(graphData, graph.region);
    });
    
    this.updateDomain(allGraphData);
  }

  private addTooltip(): void {
    const tooltip = select('body')
      .append('div')
      .style('position', 'absolute')
      .style('z-index', '10')
      .style('display', 'none')
      .style('background', '#fff');

    this.svg
      .on('mouseover', (event: MouseEvent) => {
        const [x, y] = pointer(event);
        const mouseXValue = this.xScale.invert(x);
        const mouseYValue = this.yScale.invert(y);

        const mouseOverID = document
          .elementsFromPoint(event.x, event.y)
          .filter((element) => {
            return (
              element != null &&
              element != undefined &&
              element.tagName === 'path'
            );
          })[0];

        const regionName = mouseOverID ? mouseOverID.id : 'N/A';

        tooltip
          .style('display', 'block')
          .style('left', `${event.pageX}px`)
          .style('top', `${event.pageY}px`).html(`Region: ${regionName} <br/>
            Year: ${mouseXValue.toFixed(
              0
            )}<br/>${this.title}: ${mouseYValue.toFixed(2)}`);
      })
      .on('mouseout', () => {
        tooltip.style('display', 'none');
      });
  }
}
