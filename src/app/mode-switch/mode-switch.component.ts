import { Component, OnInit, Input, Output, EventEmitter } from '@angular/core';
import { Router } from '@angular/router';

@Component({
  selector: 'app-mode-switch',
  templateUrl: './mode-switch.component.html',
  styleUrls: ['./mode-switch.component.scss'],
})
export class ModeSwitchComponent implements OnInit {
  @Input() selectedTitle!: string;
  @Output() modeChanged = new EventEmitter<string>();

  constructor(private router: Router) {}

  ngOnInit() {}

  onModeChange(mode: string) {
    this.modeChanged.emit(mode);
    this.router.navigate(['/', this.selectedTitle || "workHours", mode]);
  }
}
