{
  programs.waybar = {
    enable = true;
    settings = {
      mainBar = {
        battery = {
          format-charging-healthy = "󱊦 {capacity}%";
          format-charging-early-warning = "󱊥 {capacity}%";
          format-charging-warning = "󱊤 {capacity}%";
          format-charging-critical = "󰢟 {capacity}%";
          format-discharging-healthy = "󱊣 {capacity}%";
          format-discharging-early-warning = "󱊢 {capacity}%";
          format-discharging-warning = "󱊡 {capacity}%";
          format-discharging-critical = "󱃍 {capacity}%";
          format-plugged = " {capacity}%";
          format-full = " 100%";
          states = {
            healthy = 100;
            early-warning = 45;
            warning = 30;
            critical = 15;
          };
        };
        clock = {
          actions = {
            on-click-backward = "tz_down";
            on-click-forward = "tz_up";
            on-click-right = "mode";
            on-scroll-down = "shift_down";
            on-scroll-up = "shift_up";
          };
          calendar = {
            mode = "year";
            mode-mon-col = 2;
            weeks-pos = "right";
            on-scroll = 1;
            on-click-right = "mode";
            format = {
              days = "<span color='#ecc6d9'><b>{}</b></span>";
              months = "<span color='#ffead3'><b>{}</b></span>";
              today = "<span color='#ff6699'><b>{}</b></span>";
              weekdays = "<span color='#ffcc66'><b>{}</b></span>";
              weeks = "<span color='#99ffdd'><b>W{}</b></span>";
            };
          };
          format = "{:%H:%M:%S}";
          interval = 1;
          tooltip-format = "<tt><small>{calendar}</small></tt>";
        };
        "custom/weather" = {
          exec = "wttrbar --location Taipei";
          format = "{}°C";
          return-type = "json";
        };
        "temperature#cpu" = {
          format = " {temperatureC}°C";
          hwmon-path = "/sys/class/hwmon/hwmon4/temp1_input";
        };
        "temperature#gpu" = {
          format = "󰢮 {temperatureC}°C";
          hwmon-path = "/sys/class/hwmon/hwmon8/temp1_input";
        };
        "temperature#nvme1" = {
          format = " {temperatureC}°C";
          hwmon-path = "/sys/class/hwmon/hwmon0/temp1_input";
        };
        tray = {
          reverse-direction = true;
          spacing = 8;
        };
        wireplumber = {
          format = " {volume}%";
          format-muted = " MUTE";
          on-click = "crosspipe";
          on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };
        layer = "bottom";
        modules-left = [ "sway/workspaces" ];
        # modules-center = [ "temperature" ];
        modules-right = [
          "temperature#cpu"
          "temperature#nvme1"
          "wireplumber"
          "battery"
          "tray"
          "custom/weather"
          "clock"
        ];
        position = "bottom";
        "sway/workspaces" = {
          disable-scroll = true;
          # all-outputs = true;
        };
      };
    };
    style = builtins.readFile ./style.css;
  };
}
