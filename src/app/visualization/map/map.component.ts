import {
  Component,
  Input,
  OnChanges,
  ElementRef,
  ViewChild,
} from '@angular/core';
import * as d3 from 'd3';
import * as topojson from 'topojson-client';
import { MapDataPoint } from '../../shared/models';

@Component({
  selector: 'app-map',
  template: '<svg #svg></svg>',
  styleUrls: ['./map.component.scss'],
})
export class MapComponent implements OnChanges {
  @ViewChild('svg') svgRef!: ElementRef<SVGElement>;
  @Input() data!: MapDataPoint[];

  private width = 960;
  private height = 600;

  ngOnChanges(): void {
    if (this.data) {
      this.updateMap();
    }
  }

  updateMap(): void {
    const svg = d3.select(this.svgRef.nativeElement);
    svg.selectAll('*').remove();

    const projection = d3.geoMercator();
    const path = d3.geoPath().projection(projection);

    // Load the TopoJSON data
    d3.json("https://unpkg.com/world-atlas@1/world/110m.json").then((topology: any) => {
      // Extract the features from the TopoJSON data
      const countries = topojson.feature(topology, topology.objects.nation);

      // Draw the map
      svg.attr('width', this.width)
        .attr('height', this.height)
        .selectAll('path')
        .datum(countries)
        .enter()
        .append('path')
        .attr('d', path as any) // Add 'as any' to fix the type issue
        .attr('fill', (d: any) => this.getFillColor(d.id))
        .attr('stroke', '#ccc')
        .attr('stroke-width', 1);
    });
  }

  getFillColor(countryId: number): string {
    // Find the data for the country by its ID and calculate the color based on the value
    const countryData = this.data.find(
      (d: MapDataPoint) => d.countryId === countryId
    );

    if (countryData) {
      // You can use a color scale to map the value to a color, e.g., d3.scaleSequential or d3.scaleQuantize
      const colorScale = d3
      .scaleSequential(d3.interpolateBlues)
      .domain([0, d3.max(this.data, (d: MapDataPoint) => d.value) || 0]);
  
      return colorScale(countryData.value);
    } else {
      return '#eee';
    }
  }
}
