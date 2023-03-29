import { Component, Input } from '@angular/core';

@Component({
  selector: 'app-root',
  templateUrl: './app.component.html',
  styleUrls: ['./app.component.scss'],
})
export class AppComponent {
  selectedTitle : string = "poverty";
  selectedMode : string = "graph";

  onTitleSelected(title: string) {
    this.selectedTitle = title;
  }

  onModeChanged(mode: string) {
    this.selectedMode = mode;
  }
}
