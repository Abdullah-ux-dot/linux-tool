<code>
#!/bin/bash

# Process Management & Optimization Tool

while true
do
    clear

    echo "======================================"
    echo "   PROCESS MANAGEMENT SYSTEM"
    echo "======================================"
    echo "1. View Running Processes"
    echo "2. Monitor CPU Usage"
    echo "3. Monitor Memory Usage"
    echo "4. Find High Resource Processes"
    echo "5. Change Process Priority"
    echo "6. Generate Performance Report"
    echo "7. Exit"
    echo "======================================"

    # "|| exit" stops the menu looping forever if input ends (Ctrl+D)
    read -p "Enter your choice: " choice || exit 0

    case $choice in

        1)
            echo "Displaying Running Processes..."
            ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -15
            ;;

        2)
            echo "CPU Monitoring"
            top -b -n 1 | head -5
            ;;

        3)
            echo "Memory Monitoring"
            free -h
            ;;

        4)
            echo "High Resource Processes"
            ps -eo pid,comm,%cpu,%mem --sort=-%mem | head -10
            ;;

        5)
            echo "Process Priority Management"
            echo ""
            ps -eo pid,user,ni,comm,%cpu --sort=-%cpu | head -15
            echo ""
            read -p "Enter PID: " pid

            # PID must be a number and the process must exist
            if ! [[ $pid =~ ^[1-9][0-9]*$ ]] || ! ps -p "$pid" > /dev/null 2>&1
            then
                echo "Error: no running process with PID '$pid'."
            else
                echo "Current priority (nice value): $(ps -o ni= -p "$pid" | tr -d ' ')"
                echo "Nice values: -20 (highest priority) to 19 (lowest priority)"
                read -p "Enter new nice value: " nice_value

                if ! [[ $nice_value =~ ^(-?[1-9]|-?1[0-9]|-20|0)$ ]]
                then
                    echo "Error: nice value must be a number from -20 to 19."
                else
                    # Raising priority, or changing another user's process, needs root
                    if ! renice -n "$nice_value" -p "$pid" > /dev/null 2>&1
                    then
                        echo "Administrator permission is needed for this change."
                        sudo renice -n "$nice_value" -p "$pid" > /dev/null
                    fi

                    # Read the value back to confirm the change really happened
                    new_value=$(ps -o ni= -p "$pid" | tr -d ' ')
                    if [ "$new_value" = "$nice_value" ]
                    then
                        echo "Success! Priority of PID $pid is now $new_value."
                    else
                        echo "Error: priority was not changed."
                    fi
                fi
            fi
            ;;

        6)
            echo "Generating Performance Report..."
            report="performance_report_$(date +%Y-%m-%d_%H-%M-%S).txt"

            # Everything printed inside { } is saved to the report file
            if {
                echo "======================================"
                echo "   SYSTEM PERFORMANCE REPORT"
                echo "======================================"
                echo "Generated on : $(date)"
                echo "Hostname     : $(uname -n)"
                echo "User         : $(whoami)"
                echo ""
                echo "--- CPU SUMMARY ---"
                top -b -n 1 | head -5
                echo ""
                echo "--- MEMORY USAGE ---"
                free -h
                echo ""
                echo "--- DISK USAGE ---"
                df -h /
                echo ""
                echo "--- TOP 10 PROCESSES BY CPU ---"
                ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -11
                echo ""
                echo "--- TOP 10 PROCESSES BY MEMORY ---"
                ps -eo pid,comm,%cpu,%mem --sort=-%mem | head -11
                echo ""
                echo "Total processes: $(ps -e --no-headers | wc -l)"
            } > "$report"
            then
                cat "$report"
                echo ""
                echo "Report saved to: $(pwd)/$report"
            else
                echo "Error: could not save the report in $(pwd)"
            fi
            ;;

        7)
            echo "Thank you for using our system!"
            exit 0
            ;;

        *)
            echo "Invalid choice! Try again."
            ;;

    esac

    echo ""
    read -p "Press Enter to continue..."

done
