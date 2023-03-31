import { Component, OnInit, ElementRef, ViewChild } from '@angular/core';
import { LineGraph } from '../graph/line-graph';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { QueryResultData } from '../models/query-result.model';
import {ApiService} from '../services/api.service';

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

  constructor(private apiService: ApiService, private route: ActivatedRoute) {}

  ngOnInit(): void {
    this.route.paramMap.subscribe((params: ParamMap) => {
      this.title = params.get('title') || 'poverty';
      this.mode = params.get('mode') || 'graph';
    });
    this.lineGraph = new LineGraph(this.graphContainer);
    this.apiService.getData().subscribe((data: QueryResultData) => {
      this.lineGraph.setData(data);
    });
  }

  // private fetchData(): void {
  //   this.dataService.getPovertyData("graph").subscribe((data: { count: number, year: number }[]) => {
  //     this.lineGraph.setData(data);
  //   });
  // }
}