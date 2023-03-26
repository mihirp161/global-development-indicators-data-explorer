import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';

const routes: Routes = [
  { path: '', redirectTo: '/poverty', pathMatch: 'full' },
  { path: 'poverty', loadChildren: () => import('./visualization/visualization.module').then(m => m.VisualizationModule) },
];

@NgModule({
  imports: [RouterModule.forRoot(routes)],
  exports: [RouterModule]
})
export class AppRoutingModule { }