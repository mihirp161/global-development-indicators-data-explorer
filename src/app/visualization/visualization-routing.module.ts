import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { VisualizationComponent } from './visualization.component';
import { MapComponent } from './map/map.component';
import { GraphComponent } from './graph/graph.component';

const routes: Routes = [
  {
    path: '',
    component: VisualizationComponent,
    children: [
      { path: 'map', component: MapComponent },
      { path: 'graph', component: GraphComponent },
      { path: '', redirectTo: 'map', pathMatch: 'full' }
    ]
  }
];

@NgModule({
  imports: [RouterModule.forChild(routes)],
  exports: [RouterModule]
})
export class VisualizationRoutingModule { }
