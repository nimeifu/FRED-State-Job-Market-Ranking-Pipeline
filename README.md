# FRED-State-Job-Market-Ranking-Pipeline

## Problem Statement

When job seekers evaluate where to relocate, they often look at raw job counts — but a state with 10 million jobs and 20 million people competing isn't necessarily a better market than a state with 500,000 jobs and 700,000 people. Large job counts in heavily populated states are misleading without normalization.

This pipeline ingests employment and unemployment data from the Federal Reserve Economic Data (FRED) API, normalizes it using per-capita and rate-based metrics, and produces a composite job market score for all 50 US states. The result is a dashboard that helps job seekers identify states with genuinely strong job markets — low unemployment combined with growing employment — regardless of state size.

<img width="3454" height="2659" alt="Architecture" src="https://github.com/user-attachments/assets/9e50c4e9-25ec-4936-808a-f3d599e5a98e" />

### Technologies Used

Bruin: 
Pipeline orchestration, ingestion, transformation, quality checks

PostgreSQL (AWS RDS): Cloud data warehouse

Terraform: Infrastructure as Code

Metabase: Dashboard and visualization

FRED API: Data source (Federal Reserve Economic Data)

AWS S3: Cloud storage

### Dashboard (Metabase)

<img width="1068" height="838" alt="image" src="https://github.com/user-attachments/assets/1f2d2012-623c-4ef1-a934-d4c870ba91d9" />

Geographic view of job market quality

All 50 states ranked by composite score

Monthly unemployment trajectories

2020 - 2025 Employment growth trajectories

2020 - 2025 Unemployment trend

## Reproduce

### Prerequisites

Bruin CLI Installed

Terraform Installed

Docker Installed

AWS account with credentials configured in ~/.aws/credentials

FRED API key

### Step 1: Clone this repository

### Step 2: Configure credentials

Update .bruin.yml with your PostgreSQL connection details (for AWS RDS).

Update the api_key variable in pipeline.yml. Update default with a string of the api_key under "fred_api_key"

### Step 3: Create cloud infrastructure

cd terraform

modify main.tf

terraform init ->
terraform apply

### Step 4: Run the pipeline
bruin run .

### Step 5 Start the dashboard
docker compose up -d

Open http://localhost:3000 in your browser.

Connect Metabase to PostgreSQL:

Host: your RDS endpoint (or localhost for local)

Port: 5432

Database: fred

Username: bruin

Password: your password


