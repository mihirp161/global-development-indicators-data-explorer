import { Component, OnInit, ElementRef, ViewChild } from '@angular/core';
import { DataService } from '../services/data.service';
import { D3LineGraph } from './d3-line-graph';
import { ActivatedRoute, ParamMap } from '@angular/router';

@Component({
  selector: 'app-graph',
  templateUrl: './graph.component.html',
  styleUrls: ['./graph.component.scss']
})
export class GraphComponent implements OnInit {
  @ViewChild('graphContainer', { static: true }) graphContainer!: ElementRef;

  private lineGraph!: D3LineGraph;

  title!: string;
  mode!: string;

  constructor(private dataService: DataService, private route: ActivatedRoute) {}

  ngOnInit(): void {
    this.route.paramMap.subscribe((params: ParamMap) => {
      this.title = params.get('title') || 'poverty';
      this.mode = params.get('mode') || 'graph';
    });
    this.lineGraph = new D3LineGraph(this.graphContainer);
    this.fetchData();
  }

  private fetchData(): void {
    this.dataService.getPovertyData("graph").subscribe((data: { count: number, year: number }[]) => {
      this.lineGraph.setData(data);
    });
  }
}