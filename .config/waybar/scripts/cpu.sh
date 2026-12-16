
#!/usr/bin/env bash

STATE_FILE="/tmp/waybar-cpu-stat-$UID"

# CPU usage
read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat

TOTAL=$((user + nice + system + idle + iowait + irq + softirq + steal))
IDLE=$((idle + iowait))
USAGE="N/A"

if [[ -r "$STATE_FILE" ]]; then
    read -r OLD_TOTAL OLD_IDLE < "$STATE_FILE"

    DELTA_TOTAL=$((TOTAL - OLD_TOTAL))
    DELTA_IDLE=$((IDLE - OLD_IDLE))

    if (( DELTA_TOTAL > 0 )); then
        USAGE=$((100 * (DELTA_TOTAL - DELTA_IDLE) / DELTA_TOTAL))
    fi
fi

printf '%s %s\n' "$TOTAL" "$IDLE" > "$STATE_FILE"

# CPU temperature
TEMP="N/A"

for hwmon in /sys/class/hwmon/hwmon*; do
    [[ -r "$hwmon/name" ]] || continue

    SENSOR=$(< "$hwmon/name")

    case "$SENSOR" in
        coretemp|k10temp|zenpower)
            for label in "$hwmon"/temp*_label; do
                [[ -r "$label" ]] || continue

                LABEL=$(< "$label")

                case "$LABEL" in
                    "Package id 0"|"Tctl"|"Tdie")
                        INPUT="${label%_label}_input"
                        if [[ -r "$INPUT" ]]; then
                            TEMP=$(( $(< "$INPUT") / 1000 ))
                            break 2
                        fi
                        ;;
                esac
            done

            # Fallback for sensors without labels
            if [[ "$TEMP" == "N/A" && -r "$hwmon/temp1_input" ]]; then
                TEMP=$(( $(< "$hwmon/temp1_input") / 1000 ))
                break
            fi
            ;;
    esac
done

printf '{"text":"  %s%%","tooltip":"CPU Usage: %s%%\\nCPU Temperature: %s°C"}\n' \
    "$USAGE" "$USAGE" "$TEMP"
