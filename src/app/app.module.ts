import { BrowserModule } from '@angular/platform-browser';
import { BrowserAnimationsModule } from '@angular/platform-browser/animations';
import { NgModule } from '@angular/core';
import { HttpClientModule } from '@angular/common/http';

import { DataService } from './services/data.service';
import { AppComponent } from './app.component';
import { VisualizationModule } from './visualization/visualization.module';

import { AppRoutingModule } from './app-routing.module';

@NgModule({
  declarations: [
    AppComponent,
  ],
  imports: [
    BrowserModule,
    HttpClientModule,
    BrowserAnimationsModule,
    AppRoutingModule,
    VisualizationModule
  ],
  providers: [DataService],
  bootstrap: [AppComponent],
})
export class AppModule {}
