
    #!/usr/bin/env bash

    GPU_TEXT="󰢮 N/A%   N/A°C"
    GPU_TOOLTIP=""
    GPU_COUNT=0

    add_gpu() {
        local name="$1"
        local usage="$2"
        local temp="$3"
        local fan="$4"
        local power="$5"

        GPU_COUNT=$((GPU_COUNT + 1))

        if [[ -z "$GPU_TOOLTIP" ]]; then
            GPU_TEXT="󰢮 ${usage}%   ${temp}°C"
        else
            GPU_TOOLTIP+=$'\n\n'
        fi

        GPU_TOOLTIP+="${name}"$'\n'
        GPU_TOOLTIP+="Usage: ${usage}%"$'\n'
        GPU_TOOLTIP+="Temperature: ${temp}°C"$'\n'
        GPU_TOOLTIP+="Fan: ${fan}"$'\n'
        GPU_TOOLTIP+="Power: ${power}"
    }

    # Detect AMD and Intel GPUs through DRM
    for card in /sys/class/drm/card[0-9]*; do
        [[ -e "$card/device/vendor" ]] || continue

        device="$card/device"
        vendor=$(< "$device/vendor")

        [[ "$vendor" == "0x1002" || "$vendor" == "0x8086" ]] || continue

        bdf=$(basename "$(readlink -f "$device")")
        name="GPU ($vendor)"

        if command -v lspci >/dev/null 2>&1; then
            detected=$(lspci -s "$bdf" | sed 's/^[^ ]* //; s/^[^:]*: //')

    if [[ "$vendor" == "0x1002" ]]; then
        device_id=$(< "$device/device")

        if [[ "$device_id" == "0x67df" ]]; then
            name="AMD Radeon RX 570"
        else
            name="AMD Radeon Graphics"
        fi
        elif [[ "$vendor" == "0x8086" ]]; then
        name=$(echo "$detected" | sed -E 's/.*(Intel.*Graphics).*/\1/')
        fi
        fi

        usage="N/A"
        temp="N/A"
        fan="N/A"
        power="N/A"

        # GPU utilization
        if [[ -r "$device/gpu_busy_percent" ]]; then
            usage=$(< "$device/gpu_busy_percent")
        fi

        # Hardware monitoring
        for hwmon in "$device"/hwmon/hwmon*; do
            [[ -d "$hwmon" ]] || continue

            # Temperature
            for sensor in "$hwmon"/temp*_input; do
                [[ -r "$sensor" ]] || continue
                temp=$(( $(< "$sensor") / 1000 ))
                break
            done

            # AMD fan speed
            if [[ "$vendor" == "0x1002" && -r "$hwmon/fan1_input" ]]; then
                fan="$(< "$hwmon/fan1_input") RPM"
            fi

            # Power in microwatts
            if [[ "$vendor" == "0x1002" && -r "$hwmon/power1_input" ]]; then
                power=$(awk '{printf "%.1f W", $1 / 1000000}' "$hwmon/power1_input")
            fi
        done

        add_gpu "$name" "$usage" "$temp" "$fan" "$power"
    done

    # Detect NVIDIA GPUs through nvidia-smi
    if command -v nvidia-smi >/dev/null 2>&1; then
        while IFS=',' read -r name usage temp fan power; do
            [[ -n "$name" ]] || continue

            name=$(echo "$name" | xargs)
            usage=$(echo "$usage" | xargs)
            temp=$(echo "$temp" | xargs)
            fan=$(echo "$fan" | xargs)
            power=$(echo "$power" | xargs)

            [[ "$usage" == "[N/A]" ]] && usage="N/A"
            [[ "$temp" == "[N/A]" ]] && temp="N/A"
            [[ "$fan" == "[N/A]" ]] && fan="N/A"
            [[ "$power" == "[N/A]" ]] && power="N/A"

            [[ "$fan" != "N/A" ]] && fan+=" %"
            [[ "$power" != "N/A" ]] && power+=" W"

            add_gpu "$name" "$usage" "$temp" "$fan" "$power"
        done < <(
            nvidia-smi \
                --query-gpu=name,utilization.gpu,temperature.gpu,fan.speed,power.draw \
                --format=csv,noheader,nounits 2>/dev/null
        )
    fi

    [[ -n "$GPU_TOOLTIP" ]] || GPU_TOOLTIP="No supported GPU detected"

    # Output valid JSON for Waybar
    export GPU_TEXT GPU_TOOLTIP

    python3 -c '
    import json
    import os

    print(json.dumps({
        "text": os.environ["GPU_TEXT"],
        "tooltip": os.environ["GPU_TOOLTIP"]
    }))
    '
