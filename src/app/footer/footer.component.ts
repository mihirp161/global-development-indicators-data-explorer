import { Component, EventEmitter, Output } from '@angular/core';

@Component({
  selector: 'app-footer',
  templateUrl: './footer.component.html',
  styleUrls: ['./footer.component.scss']
})
export class FooterComponent {
  @Output() selectedTitle = new EventEmitter<string>();

  onTitleSelected(title: string) {
    this.selectedTitle.emit(title);
  }
}
