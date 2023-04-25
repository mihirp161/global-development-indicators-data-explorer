import { Component, Inject, inject } from '@angular/core';
import { MatSnackBar, MatSnackBarRef, MAT_SNACK_BAR_DATA } from '@angular/material/snack-bar';
import { ApiService } from '../services/api.service';

@Component({
  selector: 'tuples-button',
  templateUrl: './tuples-button.component.html',
  styleUrls: ['./tuples-button.component.scss']
})
export class TuplesButtonComponent {
  // on click, open a modal that displays the number of tuples as a snackbar
  constructor(private snackBar: MatSnackBar) {  }

  openSnackBar() {
    this.snackBar.openFromComponent(NumTuplesComponent, {   });
  }
}
@Component({
  selector: 'tuples-button-snack',
  templateUrl: 'tuples-button-snack.component.html',
  styles: [
    `
    :host {
      display: flex;
    }

    .example-pizza-party {
      color: hotpink;
    }
  `,
  ],
})
export class NumTuplesComponent {
  numTuples: number = 0;
  // on click, open a modal that displays the number of tuples as a snackbar
  constructor(private apiService: ApiService) { 
      this.apiService.fetchNumTuples().subscribe((data: any) => {
        this.numTuples = data[0];
      });
    }
  snackBarRef = inject(MatSnackBarRef);
}