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

cp rabbitmq.repo /etc/yum.repos.d/rabbitmq.repo

validate $? "adding rabbitmq repo"

dnf install erlang rabbitmq-server -y &>> $logs_file
validate $? "installing Rabbit MQ Server"

systemctl enable rabbitmq-server &>> $logs_file
systemctl start rabbitmq-server &>> $logs_file

validate $? "enable and start rabbitmq server"

 sudo rabbitmqctl list_users | grep -qw "roboshop"
 if [ $? -ne 0 ]; then

    rabbitmqctl add_user roboshop roboshop123 &>> $logs_file
    validate $? "Creating RabbitMQ user for Roboshop"
else
    echo -e "$(timestamp) [INFO] Rabitmq user alreday exitst ....${Y}SKIPPING${N}"
fi


rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*" &>> $logs_file

validate $? "setting permisson for Roboshop"

echo "$(timestamp) [INFO] script completed in $SECONDS"
echo "$(timestamp) [INFO] ======= Script completed Execution ========" | tee -a $logs_file
