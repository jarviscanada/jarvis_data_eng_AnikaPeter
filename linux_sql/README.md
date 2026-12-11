# Introduction

This project monitors servers' performance and stores its data for Jarvis Linux Cluster Administration (LCA)'s business needs. This project is designed to persist hardware specifications and usage data into a database using PostgreSQL, a Relational Database Management System (RDBMS) in a Docker container and volume. Automation is set up using `crontab` so one does not need to manually request an update of the hardware usage data. By having this data available, LCA can optimize the use of their existing servers, or consider adding or reducing the number of servers needed. The technologies used in this project are Linux CLI, Bash, PostgreSQL, Docker, IntelliJ IDEA, Vim, Git and GitHub.


# Quick Start
In order to run this project you will need to be in the terminal operating from the project's root directory, `jarvis_data_eng_[name]/linux_sql/`.

## 1. Start a PSQL Instance Using `psql_docker.sh`  
Use the command: `./scripts/psql_docker.sh create [db_username] [db_password]`  
>Where the placeholder `[db_username]` is the database username, e.g., `rocky`, and `[db_password]` is the database password e.g., `password`.
To start/restart or stops the container:   
Use the command `./scripts/psql_docker.sh start` or `./scripts/psql_docker.sh stop`.

## 2. Create and View Table 
In order to see structure of database, run the command: `psql -h [psql_host] -U [psql_username] -d [db_name] -f sql/ddl.sql`. Table structure was created in the file `ddl.sql`.

File `host_info.sh` enables  input into database. (Run once)
This command inputs this data: `bash scripts/host_info.sh "localhost" 5432 "host_agent" "postgres" "mypassword"`  

File `host_usage.sh` enables hardware usage data input into the DB. (Can run manually)
This command inputs this data: `bash scripts/host_usage.sh localhost 5432 host_agent postgres password`

> [psql_host] denotes database server host e.g., `localhost`  
> [psql_port] denotes the port, e.g. `5432` 
> [psql_username] denotes database username e.g., `postgres`  
> [db_name] denotes database name to connect to e.g., `host_agent`  
> [db_username] denotes database username e.g., `postgres`  
> [db_password] denotes database password e.g., `mypassword`

## 3. Crontab Setup  
This setup is used specifically to automate persisting of hardware usage data. Instead of manually running the `host_usage.sh` script, `crontab` inputs the data every 1 minute. 

# Implementation
Discuss how you implement the project.
# Architecture
![Image of Architecture](assets/linux_cluster_monitoring.png)

# Scripts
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

# Test
How did you test your bash scripts DDL? What was the result?

# Deployment
In deployment I wanted to see how often crontab was gathering hardware usage data. Using qHow did you deploy your app? (e.g. Github, crontab, docker)

# Improvements
Write at least three things you want to improve 
e.g. 
- handle hardware updates 
- blah
- blah
