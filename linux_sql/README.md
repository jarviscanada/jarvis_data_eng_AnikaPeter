# Introduction

1. Design of project
2. Use of project: This project sets up a docker container and records hardware specs and usage data into a database. 
3. Product users 
4. Technologies: The technology are used are Linux command lines, Bash, PostgreSQL, docker, IDE, git and GitHub.

# Quick Start

### Start a psql instance using psql_docker.sh
Use the command: `./scripts/psql_docker.sh create rocky password.`   

### See ongoing outputs in Database(DB)
Run the command: `psql -h localhost -U postgres -d host_agent -f sql/ddl.sql`.
Table structure was created in ddl.sql. 
File `host_info.sh` enables hardware specs data input into the DB.
File `host_usage.sh` enables hardware usage data input into the DB.

### Crontab setup
This setup allows the hardware usage data input to be automated every 1 minute, you don't have to manually run the host_usage script.  

## Implemenation
Discuss how you implement the project.
## Architecture
Draw a cluster diagram with three Linux hosts, a DB, and agents (use draw.io website). Image must be saved to the `assets` directory.

## Scripts
Shell script description and usage (use markdown code block for script usage)
- psql_docker.sh
- host_info.sh
- host_usage.sh
- crontab
- queries.sql (describe what business problem you are trying to resolve)

## Database Modeling
Describe the schema of each table using markdown table syntax (do not put any sql code)
- `host_info`
- `host_usage`

## Test
How did you test your bash scripts DDL? What was the result?

## Deployment
How did you deploy your app? (e.g. Github, crontab, docker)

## Improvements
Write at least three things you want to improve 
e.g. 
- handle hardware updates 
- blah
- blah
