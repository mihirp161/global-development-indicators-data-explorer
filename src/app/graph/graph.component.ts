import { Component, OnInit, ElementRef, ViewChild, QueryList } from '@angular/core';
import { LineGraph } from './line-graph';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { DataService } from '../services/data.service';
import { QueryTitle, queryTitles } from '../models/title.model';
import { Query, LineGraphData } from '../models/data.models';
import { catchError, map, tap } from 'rxjs';

@Component({
  selector: 'app-graph',
  templateUrl: './graph.component.html',
  styleUrls: ['./graph.component.scss']
})
export class GraphComponent implements OnInit {
  @ViewChild('graphContainer', { static: true }) graphContainer!: ElementRef;
  private lineGraph!: LineGraph;
  query!: Query;
  queryData!: LineGraphData[];

  title!: string;

  constructor(private dataService: DataService, private route: ActivatedRoute) {
    this.route.paramMap.subscribe((params: ParamMap) => {
      this.updateTitle(params);
    });
  }

  ngOnInit(): void {
    this.route.paramMap.subscribe((params: ParamMap) => {
      this.updateTitle(params);
      this.initializeLineGraph(this.title);
      this.loadData(this.title);
    });
  }

  updateTitle(params: ParamMap): void {
    this.title = params.get('title') || 'workHours';
  }

  initializeLineGraph(id: string): void {
    // Remove the previous graph if it exists.
    this.graphContainer.nativeElement.innerHTML = '';
    
    const graphTitle = queryTitles.find((queryTitle: QueryTitle) => queryTitle.id === id)?.title || '';
    const indicator = queryTitles.find((queryTitle: QueryTitle) => queryTitle.id === id)?.indicator || '';
    this.lineGraph = new LineGraph(this.graphContainer, graphTitle, indicator);
  }
  
  private loadData(id: string): void {
    this.dataService.getQueryData(id).subscribe(
      (query: Query) => {
        this.query = query;
        console.log('queryData:', this.query);
        this.lineGraph.updateData(this.query);
      }
    );
  }
}
