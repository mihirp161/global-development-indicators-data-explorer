import { BrowserModule } from '@angular/platform-browser';
import { BrowserAnimationsModule } from '@angular/platform-browser/animations';
import { NgModule } from '@angular/core';
import { HttpClientModule } from '@angular/common/http';

import { DataService } from './services/data.service';
import { AppComponent } from './app.component';
import { MaterialModule } from './material.module';
import { QueryListComponent } from './query-list/query-list.component';

import { AppRoutingModule } from './app-routing.module';
import { TuplesButtonComponent } from './tuples-button/tuples-button.component';
import { NumTuplesComponent } from './tuples-button/tuples-button.component';
import { HeaderComponent } from './header/header.component';
import { FooterComponent } from './footer/footer.component';

@NgModule({
  declarations: [
    AppComponent,
    QueryListComponent,
    TuplesButtonComponent,
    HeaderComponent,
    FooterComponent,
    NumTuplesComponent,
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
