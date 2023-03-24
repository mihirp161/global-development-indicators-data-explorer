import { BrowserModule } from '@angular/platform-browser';
import { BrowserAnimationsModule } from '@angular/platform-browser/animations';
import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';

import { HttpClientModule } from '@angular/common/http';

import { DataService } from './services/data.service';

import { AppComponent } from './app.component';
import { VisualizationComponent } from './visualization/visualization.component';
import { MapComponent } from './visualization/map/map.component';
import { GraphComponent } from './visualization/graph/graph.component';

import { FormsModule, ReactiveFormsModule } from '@angular/forms';
import { MaterialModule } from './material.module';

@NgModule({
  declarations: [
    AppComponent, 
    VisualizationComponent, 
    MapComponent, 
    GraphComponent
  ],
  imports: [
    BrowserModule, 
    BrowserAnimationsModule, 
    CommonModule,
    HttpClientModule,
    FormsModule, 
    ReactiveFormsModule,
    MaterialModule],
  providers: [DataService],
  bootstrap: [AppComponent],
})
export class AppModule {}
