## Предусловия

 - <h3>Удалённый сервер недоступен. Делаем свой стенд.</h3>
    
    - Стенд состоит из двух машин в одной сети за NAT-ом с маской подсети 10.0.2.0/24: клиент и сервер.

    | Машина | IP        |
    |:------:|:---------:|
    | Клиент | 10.0.2.15 |
    | Сервер | 10.0.2.3  |

    ![Виртуалки](img/image.png) Демонстрация виртуалок.

    - Доступ через пользователя <b>user</b> на сервере с паролем, который соответствует md5 - хешу пустого файла linux.txt

    ![Пользователь на сервере](img/user.png) Вычисление хэша, создание пользователя на сервере.

## Ход работы

 - <h3>Подключение к серверу</h3>

   ![Подключаемся](img/ssh.png) Подключение, создание директории и файла скрипта + право x для владельца.

- <h3>Написание скрипта</h3>

   - В моей практике уже приходилось писать подобный скрипт. Взял готовый, добавил информацию о процессоре. По поводу $CITY не понял. Такая переменная не инициализирована ни у меня на федоре, ни в астре.

   ```bash
   #!/bin/bash

   # Отображает всю необходимую информацию о сервере

   UNDERLINED='\033[4m'
   BOLD='\033[1m'
   RED='\033[0;31m'
   GREEN='\033[1;32m'
   YELLOW='\033[1;33m'
   BLUE='\033[0;34m'
   MAGNETA='\033[0;35m'
   CYAN='\033[0;36m'
   WHITE='\033[0;37m'
   NC='\033[0m' # No Color (Reset)

   OUT_FILENAME="report.txt"

   output="
   ${UNDERLINED}$(date)${NC}

   ${YELLOW}Host:${NC} $(uname -n)
   ${YELLOW}IPs:${NC}
   $(ip a | grep -E "^\s*inet\s+")

   Uptime: ${GREEN}$(uptime | awk -F, '{print $1}' | xargs)${NC}
   Load Avarage: ${CYAN}$(cat /proc/loadavg | cut -d' ' -f1-3)${NC}
   OS Version: ${GREEN}$(cat /etc/os-release | grep -i '^pretty.*=' | awk -F'=' '{print $2}')${NC}
   Kernel Version: ${GREEN}$(uname -r)${NC}
   Registered users: ${GREEN}$(users)${NC}

   ${YELLOW}Memory:${NC}
   `free -b | awk 'NR == 2 {\
      print "Total: " $2/1024/1024/1024 " Gb"; \
      print "Used: " $3/1024/1024/1024 " Gb (" $3/$2*100 "%)"; \
      print "Free: " $4/1024/1024/1024 " Gb (" $4/$2*100 "%)"; \
      print "Available: " $7/1024/1024/1024 " Gb (" $7/$2*100 "%)" \
   }'`

   ${YELLOW}CPU:${NC}
   $(cat /proc/cpuinfo | grep "model name" | uniq)
   $(cat /proc/cpuinfo | grep "cpu cores" | uniq)

   ${YELLOW}Disk usage:${NC}
   $(df -hx tmpfs -x devtmpfs)

   ${YELLOW}TOP10 by memory cons:${NC}
   $(ps -eo pid,%mem,rss,comm --sort=-%mem | head -10 | numfmt --header --field=3 --to=iec --from-unit=Ki)

   ${YELLOW}TOP10 by CPU cons:${NC}
   $(ps -eo pid,%cpu,time,comm --sort=-%cpu | head -10)
   "
   echo -e "$output" | tee "${OUT_FILENAME}"
   ```

   ![Пример вывода](img/out.png) Пример вывода скрипта.

- <h3>Архивация и отправка на клиент</h3>

   ![tar и scp](img/tar-scp.png) Создаём архив, пересылаем с сервера на клиент.