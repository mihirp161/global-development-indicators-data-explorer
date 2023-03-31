import { Component, ElementRef, OnInit, ViewChild } from '@angular/core';
import { LineGraph, LineGraphData } from './line-graph';

@Component({
  selector: 'app-line-graph',
  template: '<div #hostElement></div>',
  styleUrls: ['./line-graph.component.scss']
})
export class LineGraphComponent implements OnInit {
  @ViewChild('hostElement', { static: true }) hostElement!: ElementRef;
  private lineGraph!: LineGraph;

  ngOnInit(): void {
    this.lineGraph = new LineGraph(this.hostElement);
    this.lineGraph.setData(this.getSampleData());
  }

  private getSampleData(): LineGraphData[] {
    return [
      { year: 1960, value: 50 },
      { year: 1970, value: 40 },
      { year: 1980, value: 35 },
      { year: 1990, value: 30 },
      { year: 2000, value: 25 },
      { year: 2010, value: 20 },
      { year: 2020, value: 15 },
      ];
      }
// Add other methods to update data or customization as needed
}