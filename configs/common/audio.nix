{
  lib,
  config,
  pkgs,
  ...
}:
with lib; let
  cfg = config.modules.desktopAudio;
in {
  options.modules.desktopAudio = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Flag if Desktop Audio is Enabled.";
    };
  };

  config = mkIf cfg.enable {
    users.users.a4blue.extraGroups = ["audio"];
    environment.systemPackages = [pkgs.deepfilternet];
    boot = {
      kernel.sysctl = {
        "vm.swappiness" = 10;
      };
      kernelParams = ["threadirqs"];
    };
    security.pam.loginLimits = [
      {
        domain = "@audio";
        item = "memlock";
        type = "-";
        value = "unlimited";
      }
      {
        domain = "@audio";
        item = "rtprio";
        type = "-";
        value = "99";
      }
      {
        domain = "@audio";
        item = "nofile";
        type = "-";
        value = "99999";
      }
      {
        domain = "@audio";
        item = "nice";
        type = "-";
        value = "-11";
      }
    ];
    services.udev.extraRules = ''
      KERNEL=="rtc0", GROUP="audio"
      KERNEL=="hpet", GROUP="audio"
      DEVPATH=="/devices/virtual/misc/cpu_dma_latency", OWNER="root", GROUP="audio", MODE="0660"
    '';

    services.pipewire = {
      enable = true;
      audio.enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
      extraConfig.pipewire = {
        "51-disable-suspension" = {
          "monitor.alsa.rules" = [
            {
              "matches" = [
                {
                  "node.name" = "~alsa_input.*";
                }
                {
                  "node.name" = "~alsa_output.*";
                }
              ];
              "actions" = {
                "update-props" = {
                  "session.suspend-timeout-seconds" = 0;
                };
              };
            }
          ];
        };
        "92-stutter-fix" = {
          "context.properties" = {
            "default.clock.rate" = 48000;
            "default.clock.quantum" = 256;
            "default.clock.min-quantum" = 256;
            "default.clock.max-quantum" = 512;
          };
        };
        "60-echo-cancel" = {
          "context.modules" = [
            # Echo cancellation
            {
              "name" = "libpipewire-module-echo-cancel";
              "args" = {
                # Monitor mode: Instead of creating a virtual sink into which all
                # applications must play, in PipeWire the echo cancellation module can read
                # the audio that should be cancelled directly from the current fallback
                # audio output
                "monitor.mode" = true;
                "capture.props" = {
                  "node.name" = "ec_capture";
                  "node.description" = "Echo-cancellation capture";
                  "media.name" = "Echo-cancellation capture";
                  # The audio source / microphone the echo should be cancelled from
                  # Can be found with: pw-cli list-objects Node | grep node.name
                  # Optional; if not specified the module uses/follows the fallback audio source
                  #node.target = "alsa_input.usb-UGREEN_Camera_UGREEN_Camera_SN0001-02.analog-stereo"
                  # Passive node: Do not keep the microphone alive when this capture is idle
                  "node.passive" = true;
                  # Force quantum of input stream in the graph
                  # Fiddle with if experiencing voice distortion/crackling
                  # Default: 0/unset
                  #node.force-quantum = 256
                };
                # Output sink to be filtered from input
                # Can be found with: pw-cli list-objects Node | grep node.name
                # Optional; if not specified the module uses/follows the fallback audio source
                #sink.props = {
                #   node.target = "alsa_output.pci-0000_0f_00.4.analog-stereo"
                #}
                "source.props" = {
                  # The virtual audio source that provides the echo-cancelled microphone audio
                  "node.name" = "source_ec";
                  "node.description" = "Echo-cancellation source";
                  "media.name" = "Echo-cancellation source";
                };
                "aec.args" = {
                  # Settings for the WebRTC echo cancellation engine
                  # Gain control: On-the-fly microphone audio normalization
                  # Default: false
                  # Caution, the PipeWire WebRTC source code advises against enabling it:
                  #  > Note: AGC seems to mess up with Agnostic Delay Detection, especially
                  #  > with speech, result in very poor performance, disable by default
                  #webrtc.gain_control = true
                  # Extended filter: Widened audio delay window (?)
                  # Default: true
                  # Quote from the old source of the abandoned Mozilla Positron project (2016):
                  #  > The extended filter mode gives us the flexibility to ignore the system's
                  #  > reported delays. We do this for platforms which we believe provide results
                  #  > which are incompatible with the AEC's expectations.
                  # Suggestion: Turn it off unless required
                  "webrtc.extended_filter" = false;
                };
              };
            }
          ];
        };
        "00-default-config" = {
          "default.properties" = {
            "alsa.force_premix" = false;
            "alsa.allow_mmap" = true;
          };
        };
      };
    };
  };
}
