import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TuplesButtonComponent } from './tuples-button.component';

describe('TuplesButtonComponent', () => {
  let component: TuplesButtonComponent;
  let fixture: ComponentFixture<TuplesButtonComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TuplesButtonComponent ]
    })
    .compileComponents();

    fixture = TestBed.createComponent(TuplesButtonComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
