import { Component, OnInit, Output, EventEmitter } from '@angular/core';
import { Router } from '@angular/router';
import { QueryTitle, queryTitles } from '../models/title.model';


@Component({
  selector: 'app-query-list',
  templateUrl: './query-list.component.html',
  styleUrls: ['./query-list.component.scss'],
})
export class QueryListComponent implements OnInit {
  queryTitles = ['workHours', 'poverty', 'literacy', 'military', 'immigrants'];
  @Output() titleSelected = new EventEmitter<string>();

  constructor(private router: Router) {
    this.queryTitles = queryTitles.map((title: QueryTitle) => title.id);
  }

  ngOnInit() {}

  onTitleSelect(title: string) {
    this.titleSelected.emit(title);
    this.router.navigate(['/queries/', title]);
  }
}
