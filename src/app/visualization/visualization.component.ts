import { Component, OnInit, OnDestroy } from '@angular/core';
import { DataService } from "../services/data.service";
import { QueryParams, GraphDataPoint, MapDataPoint } from '../shared/models';

@Component({
	selector: "app-visualization",
	templateUrl: "./visualization.component.html",
	styleUrls: ["./visualization.component.scss"],
})
export class VisualizationComponent implements OnInit, OnDestroy {
	data: Array<GraphDataPoint | MapDataPoint> = [];
	displayMode: "graph" | "map" = "graph";
	groupMode: "region" | "country" = "region";
	timeRange = { start: 1990, end: 2020 };
	selectedVariable = "GDP";

	constructor(private dataService: DataService) {}

	ngOnInit(): void {
		this.updateVisualization();
	}

	ngOnDestroy(): void {
		// Unsubscribe from any subscriptions
		
	}

	updateGraph(data: any): void {
		// Update the line graph component with the new data
	}

	updateMap(data: any): void {
		// Update the geographical map component with the new data
	}

	updateVisualization(): void {
		const queryParams: QueryParams = {
			timeRange: this.timeRange,
			regionOrCountry: this.groupMode,
			variable: this.selectedVariable,
		};

		this.dataService.queryData(queryParams).subscribe((data) => {
			this.data = data; // Update the data property with the new data
			
			// Update the graph or map component with the new data
			if (this.displayMode === "graph") {
				this.updateGraph(data);
			} else {
				this.updateMap(data);
			}
		});
	}
}
