#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

if [ $user_id -ne 0 ]; then
    echo "Please run thisnacript with sudo access..."
    exit 1
fi

mkdir -p $logs_folder

#echo "Script started execution at $(date +"%F %T")" &>> $logs_file

timestamp(){
    date +"%F %T"
}

validate(){
    if [ $1 -ne 0 ]; then
        echo -e "$(timestamp) [ERROR] ${2}..${R}Failed${N}" | tee -a $logs_file
        exit 1
    else
        echo  -e "$(timestamp) [INFO] {$2}.. ${G}Success${N}" | tee -a $logs_file
     fi
}

echo "$(timestamp) [INFO] ======= Script started Execution ========" | tee -a $logs_file

dnf module enable mysql:8.4 -y
dnf install mysql-server -y

validate $? "Installing mysql server"

systemctl enable mysqld
systemctl start mysqld

validate $? "enable and start mysql"

mysql_secure_installation --set-root-pass ExpenseApp@1
validate $? "setup MSQL root password"

echo "$(timestamp) [INFO] script completed in $SECONDS"
echo "$(timestamp) [INFO] ======= Script completed Execution ========" | tee -a $logs_file
