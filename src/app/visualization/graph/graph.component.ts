import {
  Component,
  Input,
  OnChanges,
  ElementRef,
  ViewChild,
} from '@angular/core';
import * as d3 from 'd3';
import { GraphDataPoint } from '../../shared/models';

@Component({
  selector: 'app-graph',
  template: '<svg #svg></svg>',
  styleUrls: ['./graph.component.scss'],
})
export class GraphComponent implements OnChanges {
  @ViewChild('svg') svgRef!: ElementRef<SVGElement>;
  @Input() data!: GraphDataPoint[];

  private margin = { top: 20, right: 20, bottom: 30, left: 50 };
  private width = 960 - this.margin.left - this.margin.right;
  private height = 500 - this.margin.top - this.margin.bottom;

  ngOnChanges(): void {
    if (this.data) {
      this.updateGraph();
    }
  }

  updateGraph(): void {
    const svg = d3.select(this.svgRef.nativeElement);
    svg.selectAll('*').remove();

    const x = d3
      .scaleLinear()
      .domain(
        d3.extent(this.data, (d: GraphDataPoint) => d.year) as [number, number]
      )
      .range([0, this.width]);
    const y = d3
      .scaleLinear()
      .domain([0, d3.max(this.data, (d: GraphDataPoint) => d.value) || 0])
      .range([this.height, 0]);

    const line = d3
      .line<GraphDataPoint>()
      .x((d) => x(d.year))
      .y((d) => y(d.value));

    svg
      .attr('width', this.width + this.margin.left + this.margin.right)
      .attr('height', this.height + this.margin.top + this.margin.bottom)
      .append('g')
      .attr('transform', `translate(${this.margin.left},${this.margin.top})`)
      .datum(this.data)
      .append('path')
      .attr('fill', 'none')
      .attr('stroke', 'steelblue')
      .attr('stroke-width', 1.5)
      .attr('d', line as any); // Add 'as any' to fix the type issue
  }
}
