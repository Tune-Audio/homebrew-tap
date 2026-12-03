class TuneServer < Formula
  desc "Multi-room music server (Rust) with DLNA/UPnP, streaming, and web UI"
  homepage "https://tune.audio"
  version "1.0.0-rc14.1"
  license "BUSL-1.1"

  on_macos do
    if Hardware::CPU.arm?
      url "https://download.tune.audio/1.0.0-rc14.1/tune-server-v1.0.0-rc14.1-macos-aarch64.tar.gz"
      sha256 "a69c5c99c8381e26a2b22796bf6c656c4154b78c3c1a5e043e775eb16f37d0ba"
    else
      url "https://download.tune.audio/1.0.0-rc14.1/tune-server-v1.0.0-rc14.1-macos-x86_64.tar.gz"
      sha256 "9f700b30676eb98f3fb788f45abcb7758c0424ae4ce6e2ebf2d75717d6352da9"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://download.tune.audio/1.0.0-rc14.1/tune-server-v1.0.0-rc14.1-linux-aarch64.tar.gz"
      sha256 "5b41d018077f05da7b0745372ed2a963824b37762b25043d0a32345bdf2dfd1a"
    else
      url "https://download.tune.audio/1.0.0-rc14.1/tune-server-v1.0.0-rc14.1-linux-x86_64.tar.gz"
      sha256 "82fde085d30792c72f321685c5c8b7d8f45f69b05321290ac9a34dc17ea622c8"
    end
  end

  def install
    bin.install "tune-server"
    # Aide AirPlay 2 : le serveur la cherche d'abord a cote de son executable
    # (resolve_daemon_path). Sans elle, la zone AirPlay 2 est sautee
    # (forum, fil 1612). Absente de l'archive linux-aarch64.
    bin.install "airplay-daemon" if File.exist?("airplay-daemon")
    pkgshare.install "web"
    # Greffons livres (party, playlists-converter). Copies vers var au
    # post_install : le dossier des greffons doit survivre aux mises a jour,
    # car les greffons installes depuis le catalogue y sont ecrits aussi.
    (pkgshare/"plugins").install Dir["plugins/*"] if File.directory?("plugins")

    (bin/"tune-server-launcher").write <<~EOS
      #!/bin/bash
      export PATH="#{Formula["ffmpeg"].opt_bin}:$PATH"
      export TUNE_PORT="${TUNE_PORT:-8888}"
      # opt_* et non pkgshare/bin : ces chemins sont ecrits EN DUR dans le
      # lanceur au moment de l'installation. `pkgshare` designe le Cellar
      # VERSIONNE (…/tune-server/0.9.71/share/…), donc un lanceur survivant a
      # une mise a jour continue de pointer sur l'ancienne version. Vecu : un
      # serveur 0.9.110 servant l'interface web de 0.9.71 — 39 versions
      # d'ecart sur le contrat client/serveur. `opt_pkgshare` et `opt_bin`
      # passent par le lien stable /opt/homebrew/opt/tune-server, qui suit
      # toujours la version courante.
      export TUNE_WEB_DIR="#{opt_pkgshare}/web"
      export TUNE_PLUGINS_DIR="${TUNE_PLUGINS_DIR:-#{var}/tune-server/plugins}"
      exec "#{opt_bin}/tune-server" "$@"
    EOS
    chmod 0755, bin/"tune-server-launcher"
  end

  def post_install
    (var/"tune-server").mkpath
    (var/"tune-server/artwork_cache").mkpath
    # Les greffons livres sont remis a jour a chaque installation ; les
    # greffons ajoutes depuis le catalogue (autres dossiers) restent en place.
    plugins = var/"tune-server/plugins"
    plugins.mkpath
    if (opt_pkgshare/"plugins").directory?
      (opt_pkgshare/"plugins").children.each do |src|
        rm_r plugins/src.basename if (plugins/src.basename).exist?
        cp_r src, plugins
      end
    end
  end

  def caveats
    message = <<~EOS
      Tune Server v1.0.0-rc14.1 (Rust) installed!

      Start: tune-server-launcher
      Web UI: http://localhost:8888

      Background service: brew services start tune-server

      Après une mise à jour, redémarrez le serveur :
      brew services restart tune-server (ou relancez tune-server-launcher).

      Legacy Python version: brew install tune-audio/tap/tune-server-python
    EOS
    if Tap.fetch("renesenses/tap").installed?
      message += <<~EOS

        Homebrew found the old renesenses/tap. To resolve "Formulae found in multiple taps", run:
          brew untap renesenses/tap
          brew install tune-audio/tap/tune-server
      EOS
    end
    message
  end

  service do
    run [opt_bin/"tune-server-launcher"]
    working_dir var/"tune-server"
    keep_alive true
    log_path var/"log/tune-server.log"
    error_log_path var/"log/tune-server.log"
    environment_variables PATH: std_service_path_env
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tune-server --version 2>&1", 0)
  end
end
