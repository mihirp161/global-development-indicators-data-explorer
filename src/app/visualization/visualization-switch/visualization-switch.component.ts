import { Component, EventEmitter, Output } from '@angular/core';

@Component({
  selector: 'app-visualization-switch',
  templateUrl: 'visualization-switch.component.html',
  styleUrls: ['./visualization-switch.component.scss']
})
export class VisualizationSwitchComponent {
  @Output() visualizationChange = new EventEmitter<string>();

  public onVisualizationChange(visualization: string): void {
    this.visualizationChange.emit(visualization);
  }
}
