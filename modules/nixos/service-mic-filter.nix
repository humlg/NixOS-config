{ config, lib, pkgs, ... }:

# Virtual "filtered" mic source: highpass -> RNNoise -> EQ -> gain + limiter.
# Pick it as the input in Discord (or as the default source). See docs/architecture.md.
let
  cfg = config.custom.mic-filter;
  rnnoise = "${pkgs.rnnoise-plugin}/lib/ladspa/librnnoise_ladspa.so";
  limiter = "${pkgs.ladspaPlugins}/lib/ladspa/fast_lookahead_limiter_1913.so";
in
{
  options.custom.mic-filter = {
    enable = lib.mkEnableOption "PipeWire filter-chain mic processing (denoise, EQ, gain)";

    source = lib.mkOption {
      type = lib.types.str;
      description = "node.name of the physical mic to process.";
    };

    description = lib.mkOption {
      type = lib.types.str;
      default = "Microphone (filtered)";
      description = "Name shown in the source picker.";
    };

    gainDb = lib.mkOption {
      type = lib.types.numbers.between (-20) 20;
      default = 6;
      description = "Makeup gain in dB, applied before a -1 dB lookahead limiter.";
    };

    vadThreshold = lib.mkOption {
      type = lib.types.ints.between 0 99;
      default = 60;
      description = "RNNoise voice-activity threshold (%). Higher = more aggressive gating.";
    };

    highpassHz = lib.mkOption {
      type = lib.types.number;
      default = 80;
      description = "Rumble/hum cut frequency.";
    };

    eq = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          freq = lib.mkOption { type = lib.types.number; };
          gainDb = lib.mkOption { type = lib.types.number; };
          q = lib.mkOption { type = lib.types.number; default = 1.0; };
        };
      });
      default = [
        { freq = 250;  gainDb = -3; }   # mud / boominess
        { freq = 4000; gainDb = 3; }    # presence / clarity
        { freq = 9000; gainDb = -2; q = 0.7; }  # hiss / sibilance
      ];
      description = "Peaking EQ bands, applied after denoising.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.pipewire.extraConfig.pipewire."90-mic-filter" = {
      "context.modules" = [{
        name = "libpipewire-module-filter-chain";
        args = {
          "node.description" = cfg.description;
          "media.name" = cfg.description;
          "audio.rate" = 48000;  # RNNoise only works at 48 kHz
          "filter.graph" = {
            nodes =
              [
                { type = "builtin"; name = "hp"; label = "bq_highpass";
                  control = { Freq = cfg.highpassHz; Q = 0.707; }; }
                { type = "ladspa"; name = "rnnoise"; plugin = rnnoise; label = "noise_suppressor_mono";
                  control = {
                    "VAD Threshold (%)" = cfg.vadThreshold;
                    "VAD Grace Period (ms)" = 200;
                    "Retroactive VAD Grace (ms)" = 0;
                  }; }
              ]
              ++ lib.imap0 (i: b: {
                type = "builtin"; name = "eq${toString i}"; label = "bq_peaking";
                control = { Freq = b.freq; Q = b.q; Gain = b.gainDb; };
              }) cfg.eq
              ++ [
                { type = "ladspa"; name = "limiter"; plugin = limiter; label = "fastLookaheadLimiter";
                  control = {
                    "Input gain (dB)" = cfg.gainDb;
                    "Limit (dB)" = -1;
                    "Release time (s)" = 0.1;
                  }; }
              ];
            links =
              let
                chain = [ "hp" "rnnoise" ] ++ lib.imap0 (i: _: "eq${toString i}") cfg.eq ++ [ "limiter" ];
                port = n: dir:
                  if n == "rnnoise" then (if dir == "out" then "Output" else "Input")
                  else if n == "limiter" then (if dir == "out" then "Output 1" else "Input 1")
                  else (if dir == "out" then "Out" else "In");
              in
              lib.zipListsWith (a: b: { output = "${a}:${port a "out"}"; input = "${b}:${port b "in"}"; })
                (lib.init chain) (lib.tail chain);
            inputs = [ "hp:In" ];
            outputs = [ "limiter:Output 1" ];
          };
          "capture.props" = {
            "node.name" = "capture.mic_filter";
            "node.passive" = true;
            "target.object" = cfg.source;
            "node.dont-fallback" = true;  # never silently grab another mic (or ourselves)
            "node.linger" = true;  # wait for the mic to come back instead of being destroyed — docs/architecture.md
            "audio.channels" = 1;
            "audio.position" = [ "MONO" ];
          };
          "playback.props" = {
            "node.name" = "mic_filtered";
            "media.class" = "Audio/Source";
            "audio.channels" = 1;
            "audio.position" = [ "MONO" ];
          };
        };
      }];
    };
  };
}
