import { Component } from '@angular/core';

@Component({
  selector: 'app-root',
  templateUrl: './app.component.html',
  styleUrls: ['./app.component.scss'],
})
export class AppComponent {
  selectedTitle !: string;

  onTitleSelected(title: string) {
    this.selectedTitle = title;
  }
}
