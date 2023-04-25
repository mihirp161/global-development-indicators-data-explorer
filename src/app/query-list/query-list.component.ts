import { Component, OnInit, Output, EventEmitter } from '@angular/core';
import { Router } from '@angular/router';

@Component({
  selector: 'app-query-list',
  templateUrl: './query-list.component.html',
  styleUrls: ['./query-list.component.scss'],
})
export class QueryListComponent implements OnInit {
  queryTitles = ['workHours', 'poverty', 'literacy', 'vaccination'];
  @Output() titleSelected = new EventEmitter<string>();

  constructor(private router: Router) {}

  ngOnInit() {}

  onTitleSelect(title: string) {
    this.titleSelected.emit(title);
    this.router.navigate(['/queries/', title]);
  }
}
