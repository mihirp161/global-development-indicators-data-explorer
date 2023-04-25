import { Component, OnInit, ElementRef, ViewChild } from '@angular/core';
import { LineGraph } from '../graph/line-graph';
import { ActivatedRoute, ParamMap } from '@angular/router';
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

  
  constructor(private queryDataService: QueryDataService, private route: ActivatedRoute) {
    // inject title into QueryDataService
    this.route.paramMap.subscribe((params: ParamMap) => {
      this.title = params.get('title') || 'workHours';
      this.mode = params.get('mode') || 'graph';
      this.queryDataService.loadQuery(this.title);
    }
    );
    
  }

  ngOnInit(): void {
    this.route.paramMap.subscribe((params: ParamMap) => {
      this.title = params.get('title') || 'workHours';
      this.mode = params.get('mode') || 'graph';
    });
    const title = this.getGraphTitle(this.title);
    const indicator = this.getGraphIndicator(this.title);
    this.lineGraph = new LineGraph(this.graphContainer, title, indicator);
    this.queryDataService.queries.subscribe((data: LineGraphData[]) => {
      this.lineGraph.updateData(data);
    // this.lineGraph = new LineGraph(this.graphContainer);
    // this.apiService.fetchData().subscribe((data: QueryResultData) => {
    //   this.lineGraph.setData(data);
    });
  }
  getGraphTitle(title: string): string {
    switch (title) {
      case 'poverty':
        return 'Poverty';
      case 'education':
        return 'Education';
      case 'health':
        return 'Health';
      case 'population':
        return 'Population';
      case 'workHours':
        return 'Work hours';
      default:
        return 'Poverty';
    }
  }
  getGraphIndicator(title: string): string {
    switch (title) {
      case 'poverty':
        return 'Poverty rate';
      case 'education':
        return 'Literacy rate';
      case 'health':
        return 'Life expectancy';
      case 'population':
        return 'Population';
      case 'workHours':
        return 'Work hours';
      default:
        return 'Poverty rate';
    }
  }
}