{ pkgs, ... }:

# Waytrade: Path of Exile price checks drawn into the game's frames by a
# Vulkan layer (works on niri; the game must use Proton's Wayland driver).
# https://github.com/Maselkov/poe-waytrade
#
# Steam launch options for PoE:  waytrade %command%
let
  version = "3.0.1";

  src = pkgs.fetchFromGitHub {
    owner = "Maselkov";
    repo = "poe-waytrade";
    rev = "v${version}";
    sha256 = "1v5d5qdycvc3pmzffqj718r282vjvrd8x150mywd5ib4s3zcazkv";
  };

  # ocrs's OCR models (item displays), pinned like upstream's PKGBUILD does.
  models = "https://ocrs-models.s3-accelerate.amazonaws.com";
  textDetection = pkgs.fetchurl {
    url = "${models}/text-detection.onnx";
    sha256 = "a917b23dbd9524b465df7e922641b3ff2981623df4ded5a0234004ef2fee7cfe";
  };
  textRecognition = pkgs.fetchurl {
    url = "${models}/text-recognition.onnx";
    sha256 = "86c145c2edb96c8caed5b1ebb8f44d706408922211451c309c625157dd6061c5";
  };

  # Price daemon (Rust). Started by `waytrade` outside Steam's container.
  daemon = pkgs.rustPlatform.buildRustPackage {
    pname = "poe-waytrade-daemon";
    inherit version src;
    sourceRoot = "${src.name}/daemon";
    cargoLock.lockFile = "${src}/daemon/Cargo.lock";
    env.WAYTRADE_VERSION = version;
    nativeBuildInputs = [ pkgs.makeWrapper ];
    # The OCR tests need the models next to them; skip.
    doCheck = false;
    postInstall = ''
      install -Dm644 ${textDetection} $out/share/poe-waytrade/ocrs/text-detection.onnx
      install -Dm644 ${textRecognition} $out/share/poe-waytrade/ocrs/text-recognition.onnx
      # Headless Chromium for trade searches, xdg-open for the browser.
      wrapProgram $out/bin/poe-waytrade-daemon \
        --set-default POE_WAYTRADE_OCR_MODELS $out/share/poe-waytrade/ocrs \
        --set-default POE_WAYTRADE_CHROMIUM ${pkgs.chromium}/bin/chromium \
        --prefix PATH : ${pkgs.lib.makeBinPath [ pkgs.xdg-utils ]}
    '';
  };

  # Vulkan layer (loaded into the game) + the `waytrade` launch wrapper.
  poe-waytrade = pkgs.stdenv.mkDerivation {
    pname = "poe-waytrade";
    inherit version src;

    nativeBuildInputs = with pkgs; [ cmake ninja pkg-config wayland-scanner shaderc ];
    buildInputs = with pkgs; [ wayland wayland-protocols freetype vulkan-headers ];
    env.WAYTRADE_VERSION = version;

    postInstall = ''
      substituteInPlace $out/bin/waytrade \
        --replace-fail '"''${POE_WAYTRADE_DAEMON:-poe-waytrade-daemon}"' \
                       '"''${POE_WAYTRADE_DAEMON:-${daemon}/bin/poe-waytrade-daemon}"'

      install -Dm644 -t $out/lib/systemd/user \
        $src/packaging/poe-waytrade-daemon.socket \
        $src/packaging/poe-waytrade-daemon.service
      substituteInPlace $out/lib/systemd/user/poe-waytrade-daemon.service \
        --replace-fail /usr/bin/poe-waytrade-daemon ${daemon}/bin/poe-waytrade-daemon
      ln -s ${daemon}/bin/poe-waytrade-daemon $out/bin/poe-waytrade-daemon
    '';

    meta = {
      description = "In-game price checks for Path of Exile on Wayland (Vulkan layer)";
      homepage = "https://github.com/Maselkov/poe-waytrade";
      license = pkgs.lib.licenses.gpl3Plus;
      platforms = [ "x86_64-linux" ];
    };
  };
in
{
  # In Steam's FHS environment: `waytrade` for the launch options and the
  # layer manifest under /usr/share/vulkan, where Steam's runtime finds it.
  programs.steam.extraPackages = [ poe-waytrade ];

  # Waytrade needs the game on Wine's Wayland driver (PROTON_ENABLE_WAYLAND),
  # which Valve's Proton (incl. Experimental) doesn't ship; GE-Proton does.
  # Select "GE-Proton" for PoE under Properties -> Compatibility.
  programs.steam.extraCompatPackages = [ pkgs.proton-ge-bin ];

  environment.systemPackages = [ poe-waytrade ];
}
