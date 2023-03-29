import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { VisualizationComponent } from './visualization.component';
import { MapComponent } from './map/map.component';
import { GraphComponent } from './graph/graph.component';

let currentQuery = 'poverty'

const routes: Routes = [
  {
    path: currentQuery,
    component: VisualizationComponent,
    children: [
      { path: '', redirectTo: 'map', pathMatch: 'full' },
      { path: 'map', component: MapComponent },
      { path: 'graph', component: GraphComponent }
    ]
  }
];

@NgModule({
  imports: [RouterModule.forChild(routes)],
  exports: [RouterModule]
})
export class VisualizationRoutingModule { }
