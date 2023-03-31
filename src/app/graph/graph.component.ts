import { Component, OnInit, ElementRef, ViewChild } from '@angular/core';
import { DataService } from '../services/data.service';
import { LineGraph, LineGraphData } from '../graph/line-graph';
import { ActivatedRoute, ParamMap } from '@angular/router';

@Component({
  selector: 'app-graph',
  templateUrl: './graph.component.html',
  styleUrls: ['./graph.component.scss']
})
export class GraphComponent implements OnInit {
  @ViewChild('graphContainer', { static: true }) graphContainer!: ElementRef;
  private lineGraph!: LineGraph;

  title!: string;
  mode!: string;

  constructor(private dataService: DataService, private route: ActivatedRoute) {}

  ngOnInit(): void {
    this.route.paramMap.subscribe((params: ParamMap) => {
      this.title = params.get('title') || 'poverty';
      this.mode = params.get('mode') || 'graph';
    });
    this.lineGraph = new LineGraph(this.graphContainer);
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

  // private fetchData(): void {
  //   this.dataService.getPovertyData("graph").subscribe((data: { count: number, year: number }[]) => {
  //     this.lineGraph.setData(data);
  //   });
  // }
}