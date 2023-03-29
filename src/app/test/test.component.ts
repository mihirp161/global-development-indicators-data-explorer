import { Component } from '@angular/core';
import { DataService } from '../services/data.service';

@Component({
  selector: 'app-test',
  templateUrl: './test.component.html',
  styleUrls: ['./test.component.scss']
})
export class TestComponent {
  constructor(private dataService: DataService) { }
  ngOnInit() {
    this.dataService.getTestData().subscribe(data => {
      console.log(data);
    });
  }
}
