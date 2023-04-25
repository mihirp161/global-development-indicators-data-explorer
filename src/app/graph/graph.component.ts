import { Component, OnInit, ElementRef, ViewChild } from '@angular/core';
import { LineGraph } from '../graph/line-graph';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { QueryDataService } from '../services/query-data.service';
import { LineGraphData } from '../models/line-graph-data.model';
import { QueryTitle, queryTitles } from '../models/title.model';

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
    this.route.paramMap.subscribe((params: ParamMap) => {
      this.updateTitle(params);
    });
  }

  ngOnInit(): void {
    this.route.paramMap.subscribe((params: ParamMap) => {
      this.updateTitle(params);
      this.queryDataService.loadQuery(this.title);
    });
    this.queryDataService.queries.subscribe((data: LineGraphData[]) => {
      this.initializeLineGraph();
      this.lineGraph.updateData(data);
    });
  }

  updateTitle(params: ParamMap): void {
    this.title = params.get('title') || 'workHours';
  }

  initializeLineGraph(): void {
    // Remove the previous graph if it exists.
    this.graphContainer.nativeElement.innerHTML = '';
    
    const graphTitle = this.getGraphTitle(this.title);
    const indicator = this.getGraphIndicator(this.title);
    this.lineGraph = new LineGraph(this.graphContainer, graphTitle, indicator);
  }

  getGraphTitle(id: string): string {
    return queryTitles.find((queryTitle: QueryTitle) => queryTitle.id === id)?.title || '';
  }

  getGraphIndicator(id: string): string {
    return queryTitles.find((queryTitle: QueryTitle) => queryTitle.id === id)?.indicator || '';
  }
}
