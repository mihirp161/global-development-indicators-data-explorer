import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterModule } from '@angular/router';
import { VisualizationComponent } from './visualization.component';
import { MapComponent } from './map/map.component';
import { GraphComponent } from './graph/graph.component';
import { VisualizationSwitchComponent } from './visualization-switch/visualization-switch.component';
import { VisualizationRoutingModule } from './visualization-routing.module';
import { MaterialModule } from '../material.module';

@NgModule({
  declarations: [
    VisualizationComponent,
    MapComponent,
    GraphComponent,
    VisualizationSwitchComponent
  ],
  imports: [
    CommonModule,
    RouterModule,
    VisualizationRoutingModule,
    MaterialModule
  ],
  exports: [
    VisualizationComponent,
    MaterialModule, 
    VisualizationSwitchComponent
  ]
})
export class VisualizationModule { }
