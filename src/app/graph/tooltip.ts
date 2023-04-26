import * as d3 from 'd3';
import { LineGraphData, LineGraphDataPoint } from '../models/data.models';

export class Tooltip {
  private tooltipElement: d3.Selection<HTMLDivElement, unknown, HTMLElement, any>;
  private title: string;

  constructor(title: string) {
    this.title = title;
    this.tooltipElement = d3.select('body')
        .append('div')
        .attr('class', 'tooltip')
        .style('position', 'absolute')
        .style('z-index', '10')
        .style('display', 'none')
        .style('background-color', 'white')
  }

  public show(region: string, year: string, value: number): void {
    this.tooltipElement
      .html(`Region: ${region} <br/>
             Year: ${year}<br/>
             ${this.title}: ${value.toFixed(2)}`)
      .style('display', 'block');
    console.log(`Showing tooltip for ${region} at ${year} with value ${value}`);
  }

  public hide(): void {
    this.tooltipElement.style('display', 'none');
  }

  public setPosition(x: number, y: number): void {
    this.tooltipElement.style('left', `${x}px`).style('top', `${y}px`);
  }
}
