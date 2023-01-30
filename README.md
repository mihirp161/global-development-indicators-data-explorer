# Oracle Database Project for CIS4301

(SPRING 2023)

## GLOBAL DEVELOPMENT INDICATORS DATA EXPLORER

### DESCRIPTION

#### Motivation

With a focus on parsing the World Bank's large dataset on global development indicators by country since 1960, we include data from the World Happiness Report as well as other datasets on factors like income inequality, democracy score, food prices, etc. in order to explore many potentially interesting and meaningful trends. 

#### App

> - Users can explore data used to track the relative development of countries around the world, as well as several tangentially related factors, individually by country or categorized by region/continent. 
> - Users can view different trends by selecting one from a list.
>   - The data can be viewed geographically on an interactive map, or graphically as a dynamic trend on a line graph.
>   - Users can toggle between these views.
>
> - Within each trend, users can filter the displayed data by:
>   - toggling between ‘view by country’ & ‘view by region/continent’
>   - selecting a geographical region
>   - selecting start & end years (inclusive)
>   - selecting the specific datapoints of interest

## GROUP 04

> Syeda Zahra Mahmood  
> Kathleen Minckler  
> Mihir Patel

## Installation

### Prerequisites

- [Go](https://golang.org/dl/)
- [Node.js](https://nodejs.org/en/download/)
- [Angular CLI](https://cli.angular.io/)

### Steps

1. Clone the repo
2. Install dependencies: `npm run install-dependencies`
3. Build & run the front-end: `npm run client` (leave this running)
4. Build & run the back-end: `npm run server` (leave this running)
5. Navigate to `http://localhost:4200/`

## Angular Front-end

This project was generated with [Angular CLI](https://github.com/angular/angular-cli) version 15.1.2.

### Development server

Run `ng serve` for a dev server. Navigate to `http://localhost:4200/`. The application will automatically reload if you change any of the source files.

### Code scaffolding

Run `ng generate component component-name` to generate a new component. You can also use `ng generate directive|pipe|service|class|guard|interface|enum|module`.

### Build

Run `ng build` to build the project. The build artifacts will be stored in the `dist/` directory.

### Running unit tests

Run `ng test` to execute the unit tests via [Karma](https://karma-runner.github.io).

### Further help

To get more help on the Angular CLI use `ng help` or go check out the [Angular CLI Overview and Command Reference](https://angular.io/cli) page.

## Go backend

connects to the CISE Oracle database and prints the results of a few queries.  
It is meant to be a starting point for future projects that need to connect to the CISE Oracle database.

### Installation

#### Environment Variables

##### GoLang

> For Go to compile and run, 2 environment variables [must be set properly](https://>golang.org/doc/install):
>
> - GOPATH: Root of your workspace.
>   - All Go code must be located within /GOPATH/src/
> - GOROOT: Location of Go SDK.
>   - Only necessary if you installed Go in a custom location.

##### Oracle CISE Database

> To avoid hard-coding any sensitive information into this repo, store the credentials you use to connect to the CISE Oracle database in the following environment variables on your system:
>
> - UFL_USERNAME
> - ORACLE_PASSWORD

#### Prerequisites

> - [golang](https://golang.org/dl/)
> - [UFL VPN]https://net-services.ufl.edu/provided-services/vpn/clients/)

#### Dependencies

> - [`database/sql`](https://golang.org/pkg/database/sql/): Go's standard database interface
> - [`go_ora`](github.com/sijms/go-ora/v2): connects to Oracle database
> - `time`: for time-related functions
> - `os`: reads environment variables
> - `fmt`: prints to console

#### Build & Run

> - Download & install dependencies: `go get .`
> - Build & run: `go run .`

### More Resources

[Tutorial on Go database/sql](http://go-database-sql.org/overview.html) — general introduction to working with the database/sql package

[Conversation with sijms](https://github.com/sijms/go-ora/discussions/145) — creator of the go_ora library

[Introduction and overview the Oracle VS Code extension](https://www.oracle.com/database/technologies/appdev/dotnet/odtvscodequickstart.html)

### Credits

The backend is based on the work of [lucasjellema](https://github.com/lucasjellema/go-oracle-database), who has kindly written a [tutorial](https://blogs.oracle.com/developers/post/connecting-a-go-application-to-oracle-database) explaining his code.  
I have made changes only to remove examples that are not relevant to our use case, and to simplify the code for others like myself who are new to Go.

