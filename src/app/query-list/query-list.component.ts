import { Component, OnInit, Input, Output, EventEmitter } from '@angular/core';
import { Router } from '@angular/router';

@Component({
  selector: 'app-query-list',
  templateUrl: './query-list.component.html',
  styleUrls: ['./query-list.component.scss'],
})
export class QueryListComponent implements OnInit {
  queryTitles = ['workHours', 'poverty', 'literacy', 'vaccination'];
  @Input() selectedMode !: string;
  @Output() titleSelected = new EventEmitter<string>();

  constructor(private router: Router) {}

  ngOnInit() {}

  onTitleSelect(title: string) {
    this.titleSelected.emit(title);
    this.router.navigate(['/', title, this.selectedMode || "graph"]);
  }
}
