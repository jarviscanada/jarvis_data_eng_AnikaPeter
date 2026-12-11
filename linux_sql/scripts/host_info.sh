psql_host=$1
psql_port=$2
db_name=$3
psql_user=$4
psql_password=$5

# Check # of args
if [ "$#" -ne 5 ]; then
    echo "Illegal number of parameters"
    exit 1
fi

hostname=$(hostname -f)
cpu_number=$(lscpu | egrep "^CPU\(s\):" | awk '{print $2}' | xargs)
cpu_architecture=$(lscpu | grep -i "^Architecture" | awk '{print $2}')
cpu_model=$(lscpu | grep -i "Model name" | awk -F: '{pos=index($0, ":"); print substr($0, pos+1)}' | xargs)
cpu_mhz=$(cat /proc/cpuinfo | grep 'cpu MHz'| tail -1 | awk '{print $4}')
l2_cache=$(lscpu | grep -i "L2" | awk '{print $3}')
timestamp=$(date +'%F %T')
total_mem=$(vmstat --unit M | tail -1 | awk '{print $4}')


insert_stmt="INSERT INTO host_info (hostname, cpu_number, cpu_architecture, cpu_model, cpu_mhz, l2_cache, timestamp, total_mem) 
VALUES('$hostname', $cpu_number, '$cpu_architecture', '$cpu_model', $cpu_mhz, $l2_cache, '$timestamp', $total_mem)";

psql -h $psql_host -p $psql_port -d $db_name -U $psql_user -c "$insert_stmt"
exit $?
