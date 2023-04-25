import { BrowserModule } from '@angular/platform-browser';
import { BrowserAnimationsModule } from '@angular/platform-browser/animations';
import { NgModule } from '@angular/core';
import { HttpClientModule } from '@angular/common/http';

import { DataService } from './services/data.service';
import { AppComponent } from './app.component';
import { MaterialModule } from './material.module';
import { QueryListComponent } from './query-list/query-list.component';

import { AppRoutingModule } from './app-routing.module';
import { ModeSwitchComponent } from './mode-switch/mode-switch.component';
import { TuplesButtonComponent } from './tuples-button/tuples-button.component';

@NgModule({
  declarations: [
    AppComponent,
    QueryListComponent,
    ModeSwitchComponent,
    TuplesButtonComponent
  ],
  imports: [
    BrowserModule,
    HttpClientModule,
    BrowserAnimationsModule,
    AppRoutingModule,
    MaterialModule
  ],
  providers: [DataService],
  bootstrap: [AppComponent],
})
export class AppModule {}
