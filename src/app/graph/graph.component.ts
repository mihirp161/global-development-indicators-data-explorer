import { Component, OnInit, ElementRef, ViewChild } from '@angular/core';
import { LineGraph } from '../graph/line-graph';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { QueryDataService } from '../services/query-data.service';
import { LineGraphData } from '../models/line-graph-data.model';
import {QueryTitle, queryTitles} from '../models/title.model';

@Component({
  selector: 'app-graph',
  templateUrl: './graph.component.html',
  styleUrls: ['./graph.component.scss']
})
export class GraphComponent implements OnInit {
  @ViewChild('graphContainer', { static: true }) graphContainer!: ElementRef;
  private lineGraph!: LineGraph;

  title!: string;

  
  constructor(private queryDataService: QueryDataService, private route: ActivatedRoute) {
    // inject title into QueryDataService
    this.route.paramMap.subscribe((params: ParamMap) => {
      this.title = params.get('title') || 'workHours';
      this.queryDataService.loadQuery(this.title);
    }
    );
    
  }

  ngOnInit(): void {
    this.route.paramMap.subscribe((params: ParamMap) => {
      this.title = params.get('title') || 'workHours';
    });
    const title = this.getGraphTitle(this.title);
    const indicator = this.getGraphIndicator(this.title);
    this.lineGraph = new LineGraph(this.graphContainer, title, indicator);
    this.queryDataService.queries.subscribe((data: LineGraphData[]) => {
      this.lineGraph.updateData(data);
    });
  }
  getGraphTitle(id: string): string {
    return queryTitles.find((queryTitle: QueryTitle) => queryTitle.id === id)?.title || '';
  }
  getGraphIndicator(id: string): string {
    return queryTitles.find((queryTitle: QueryTitle) => queryTitle.id === id)?.indicator || '';
  }
}