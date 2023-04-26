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

- [Node.js](https://nodejs.org/en/download/)
- [Angular CLI](https://cli.angular.io/)
- [Python 3.11](https://www.python.org/downloads/)
- [UFL VPN](https://net-services.ufl.edu/provided-services/vpn/clients/)

## Running the Full-Stack App

1. Clone the repo
2. Install dependencies: `npm run install-dependencies`
3. Build & run the front-end: `npm run client` (leave this running)
4. Build & run the back-end: `npm run server` (leave this running)
5. Navigate to `http://localhost:4200/`

## Running Client & Server Separately

### Build & Run Frontend

> - Download & install dependencies: `npm install`
> - Build & run: `ng serve`
> - Run tests: `ng test`

### Backend

#### Backend: Build & Run Server

> - Download & install dependencies: `pipenv install`
> - Build & run: `flask run` or `npm run server`
> - Alternatively, run the server in development mode: `npm run server-dev`

Both versions start the server/API on port 4021.

#### Back-end: Oracle CISE Database

> To avoid hard-coding any sensitive information into this repo, store the credentials you use to connect to the CISE Oracle database in the following environment variables on your system:
>
> - ORACLE_USERNAME
> - ORACLE_PASSWORD

#### Backend: Dependencies & pipenv

pipenv is the Python equivalent of npm. In larger projects like these, a package manager like this is used to manage all dependencies and environmental variables at once. These dependencies are listed in `Pipfile`, which is the Python equivalent of JavaScript's `package.json`.

> - Check if pipenv is installed: `pipenv --version`
> - Install pipenv: `pip install pipenv`
>   - Once the install is finished, close and reopen the command line.
>   - If you get some variation of the error `pipenv: command not recognized`, you will need to add pipenv's install location to your PATH variable: `where pipenv`
>     - Copy the output of this command and paste it into your PATH variable.
> - Install back-end dependencies: `pipenv install`
>   - Once the dependencies are installed, you're done. This only needs to be done once (per machine).

#### Raw data sources
We used World Development Indicator, Gapminder, and Our World in Data [exact links coming soon....]
