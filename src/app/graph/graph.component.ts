import { Component, OnInit, ElementRef, ViewChild } from '@angular/core';
import { LineGraph } from '../graph/line-graph';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { QueryResult } from '../models/query-result.model';
import { QueryDataService } from '../services/query-data.service';
import { LineGraphData } from '../models/line-graph-data.model';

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

  constructor(private queryDataService: QueryDataService, private route: ActivatedRoute) {}

  ngOnInit(): void {
    this.route.paramMap.subscribe((params: ParamMap) => {
      this.title = params.get('title') || 'poverty';
      this.mode = params.get('mode') || 'graph';
    });
    this.lineGraph = new LineGraph(this.graphContainer);
    this.queryDataService.queries.subscribe((data: LineGraphData[]) => {
      this.lineGraph.setData(data);
    });
  }

}