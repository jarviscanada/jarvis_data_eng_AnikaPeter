# Introduction

This project monitors servers' performance and stores its data for Jarvis Linux Cluster Administration (LCA)'s business needs. This project is designed to persist hardware specifications and usage data into a database using PostgreSQL, a Relational Database Management System (RDBMS) in a Docker container and volume. Automation is set up using `crontab` so one does not need to manually request an update of the hardware usage data. By having this data available, LCA can optimize the use of their existing servers, or consider adding or reducing the number of servers needed. The technologies used in this project are Linux CLI, Bash, PostgreSQL, Docker, IntelliJ IDEA, Vim, Git and GitHub.

# Quick Start
In order to run this project you will need to be in the terminal operating from the project's root directory, `jarvis_data_eng_[name]/linux_sql/`.

### 1. Start a PSQL Instance Using `psql_docker.sh`  
Use the command: `./scripts/psql_docker.sh create [db_username] [db_password]`  
>Where the placeholder `[db_username]` is the database username, e.g., `rocky`, and `[db_password]` is the database password e.g., `password`.

To start/restart or stop the container:   
Use the command `./scripts/psql_docker.sh start` or `./scripts/psql_docker.sh stop`.

### 2. Create and View Table 
In order to see structure of database, run the command: `psql -h [psql_host] -U [db_username] -d [db_name] -f sql/ddl.sql`. Table structure was created in the file `ddl.sql`.

File `host_info.sh` inserts hardware specifications data into database. (Run once)
This command inputs this data: `bash scripts/host_info.sh [psql_host] [psql_port] [db_name] [db_username] [db_password]`  

File `host_usage.sh` inserts hardware usage data into the database. (Can run manually)
This command inputs this data: `bash scripts/host_usage.sh [psql_host] [psql_port] [db_name] [db_username] [db_password]`

> [psql_host] denotes database server host e.g., `localhost`  
> [psql_port] denotes the port, e.g. `5432`  
> [db_name] denotes database name to connect to e.g., `host_agent`  
> [db_username] denotes database username e.g., `postgres`  
> [db_password] denotes database password e.g., `mypassword`

### 3. Crontab Setup  
This setup is used specifically to automate persisting of hardware usage data. Instead of manually running the `host_usage.sh` script, `crontab` inputs the data every 1 minute. See Scripts > crontab for further steps.

# Implementation
I first set up a Docker container, using a Docker volume to persist the data, and created the `host_info` and `host_usage` tables with `ddl.sql`. I then wrote two Bash scripts that act as monitoring agents. `host_info.sh` collects each server's hardware specifications once, and `host_usage.sh` collects its current usage. Finally, I used `crontab` to run `host_usage.sh` every minute, so usage data is collected automatically.

# Architecture
![Image of Architecture](assets/linux_cluster_monitoring.png)

This diagram shows a setup of the project. It shows the servers that are being monitored and the scripts that parse data to insert into the PostgreSQL database. `host_info.sh` collects each server's hardware specifications once, and `host_usage.sh` collects its current usage using `crontab`. The Docker container runs the PostgreSQL database storing the tables `host_info` and `host_usage`. We see the volume which is connected to the container that keeps the history of the persisted data.

# Scripts
### psql_docker.sh
Creates, starts or stops the Docker container that runs the PostgreSQL database.
```bash
./scripts/psql_docker.sh create [db_username] [db_password]
./scripts/psql_docker.sh start
./scripts/psql_docker.sh stop
```
### host_info.sh
Collects the server's hardware specifications (CPU number, architecture, model, speed, L2 cache, total memory) to go into the host_info table. A unique id is generated with each server input.  
`bash scripts/host_info.sh [psql_host] [psql_port] [db_name] [db_username] [db_password]`
### host_usage.sh
Collects the server's current resource usage (free memory, CPU idle and kernel time, disk I/O, available disk space) to go into host_usage table. Designed to run every minute through `crontab`.  
`bash scripts/host_usage.sh [psql_host] [psql_port] [db_name] [db_username] [db_password]`

### crontab
Schedules `host_usage.sh` to run automatically every minute. All outputs are written to `/tmp/host_usage.log`.
```bash
# open the crontab editor
crontab -e

# add this line (replace with full path to the host_usage.sh file that crontab will manage) 
* * * * * bash /home/[username]/dev/jarvis_data_eng_[name]/linux_sql/scripts/host_usage.sh [psql_host] [psql_port] [db_name] [db_username] [db_password] > /tmp/host_usage.log
```
## Database Modeling

### `host_info`
| Column | Data Type | Description |
|---|---|---|
| `id` | `SERIAL` | The id is generated automatically. This data does not need to be parsed. Each server has a different id.|
| `hostname` | `VARCHAR` | Command: `hostname=$(hostname -f)`, Where -f means long host name. Example: jrvs-remote-desktop.northamerica-northeast2-b.c.jarvis-training-513816.internal |
| `cpu_number` | `INT2` | Number of CPUs server has. Parsed using `cpu_number=$(lscpu \| egrep "^CPU\(s\):" \| awk '{print $2}' \| xargs)`| 
| `cpu_architecture` | `VARCHAR` | Design family of CPU. Example: x86_64. Parsed using `cpu_architecture=$(lscpu \| grep -i "^Architecture" \| awk '{print $2}')`|
| `cpu_model` | `VARCHAR` | Product name. Example: Intel(R) Xeon(R) CPU @ 2.20GHz Parse using: `cpu_model=$(lscpu \| grep -i "Model name" \| awk -F: '{pos=index($0, ":"); print substr($0, pos+1)}' \| xargs)`|
| `cpu_mhz` | `FLOAT8` | CPU's speed. Example: 2200.158 in MHz. Parse using: `cpu_mhz=$(cat /proc/cpuinfo \| grep 'cpu MHz'\| tail -1 \| awk '{print $4}')`|
| `l2_cache` | `INT4` | Example: 256. Measured in kB Parse using: `l2_cache=$(lscpu \| grep -i "L2" \| awk '{print $3}')`|
| `timestamp` | `TIMESTAMP` | Example: 2026-12-08 15:28:36, Parsed using `timestamp=$(date +'%F %T')`|
| `total_mem` | `INT4` | Example: 4993. Parse using: `total_mem=$(vmstat --unit M \| tail -1 \| awk '{print $4}')`|

### `host_usage`
| Column | Data Type | Description |
|---|---|---|
| `timestamp` | `TIMESTAMP` | Example: 2026-12-08 15:32:49 Parsed using `timestamp=$(date +'%F %T')`|
| `host_id` | `SERIAL` | Example: 4|
| `memory_free` | `INT4` | Example: 4871. Parse using: `memory_free=$(echo "$vmstat_mb" \| awk '{print $4}'\| tail -n1 \| xargs)`|
| `cpu_idle` | `INT2` | Example: 97. Parse using: `cpu_idle=$(vmstat --unit M \| tail -1 \| awk -v col='15' '{print $col}')`|
| `cpu_kernel` | `INT2` | Example: 1. Parse using: `cpu_kernel=$(vmstat --unit M \| tail -1 \| awk -v col='14' '{print $col}')`|
| `disk_io` | `INT4` | Example: 0 Parse using: `disk_io=$(vmstat --unit M -d \| tail -1 \| awk -v col='10' '{print $col}')`|
| `disk_available` | `INT4` | Example: 17602. Parse using: `disk_available=$(df -BM / \| tail -1 \| awk '{print substr($4, 1, length($4)-1)}')`|

# Test
I ran `ddl.sql` to view the results of both tables and noticed some values were not inserted into the table properly; some values were wrong or missing. This happened when a parsed value did not match the column's data type or when a value was not parsed correctly.  
For example: `disk_available` is stored as an integer. When initially parsing this data I got my value with a letter `M` attached. I fixed it by using `awk`'s `substr` function to remove the last character, leaving the needed integer.   
To check that `crontab` was running every minute I ran the `ddl.sql` file to check the timestamps of the new outputs. The timestamps showed a new row added every minute, which confirmed `crontab` was working.

# Deployment

This project is version-controlled on the remote repository, GitHub. I worked in 5 feature branches while building this project, each branch focused on one part of the project.

1. feature/psql_docker: Building the Docker container and volume and running it if they didn't exist already.
2. feature/rdbms_ddl: Setting up the structures for both tables, host info and host usage.
3. feature/monitoring_agent: Using Regex pattern syntax, grep to locate and awk to extract, I parsed the data to find the hardware specifications and usage from the server and insert the data into the respective tables. This was done and completed in scripts host_info.sh and host_usage.sh. 
4. feature/crontab: After creating this branch I realized I actually did not need this branch in order to set up the crontab. Crontab lives on the server's machine and not in the project files. This branch did not change the project in any way.
5. feature/readme: Added the readme file and diagram in the assets directory to this branch.

Once a part was finished I merged its feature branch into the `develop` branch to combine everything.  
The PostgreSQL database runs in a Docker container, created by `./scripts/psql_docker.sh create [db_username] [db_password]`. After running the container, the tables are created with `ddl.sql`. The data is stored in a Docker volume, so it is kept even if the container is removed. `host_info.sh` runs once on each server, and `host_usage.sh` is scheduled with `crontab` to run every minute. The script's output is written to `/tmp/host_usage.log`.

# Improvements
- `host_info.sh` only runs once. If a server's hardware changes, or the stored CPU's model name is incorrect, I would add a way to update the existing row.
- Adjust how often `crontab` collects data, so that the persisted data stays relevant. 
- Based on usage data LCA would like to be aware of, I would add a dashboard that analyzes the hardware usage data to better support LCA's needs. 
