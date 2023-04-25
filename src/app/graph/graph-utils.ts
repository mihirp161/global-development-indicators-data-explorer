// copy these back into the LineGraph class as needed


drawLegend(labels: string[]): void {
    const legend = this.svg
      .append('g')
      .attr('class', 'legend')
      .attr('transform', `translate(${this.width - 100}, 0)`);

    let location = 0;

    for (let label of labels) {
      // draw box labelling line color
      legend
        .append('rect')
        .attr('x', 0)
        .attr('y', (location += 20))
        .attr('width', 18)
        .attr('height', 18)
        .style('fill', this.colorScale(label));

      // draw text next to box
      legend
        .append('text')
        .attr('x', 24)
        .attr('y', location)
        .attr('dy', '.35em')
        .style('text-anchor', 'start')
        .style('font-family', 'sans-serif')
        .text(label);
    }
  }