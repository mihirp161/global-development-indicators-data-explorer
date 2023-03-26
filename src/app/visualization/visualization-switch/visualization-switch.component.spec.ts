import { ComponentFixture, TestBed } from '@angular/core/testing';

import { VisualizationSwitchComponent } from './visualization-switch.component';

describe('VisualizationSwitchComponent', () => {
  let component: VisualizationSwitchComponent;
  let fixture: ComponentFixture<VisualizationSwitchComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ VisualizationSwitchComponent ]
    })
    .compileComponents();

    fixture = TestBed.createComponent(VisualizationSwitchComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
