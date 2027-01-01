{ inputs, ... }:
{
  nixpkgs.overlays = [
    inputs.nur.overlays.default
    #inputs.llm-agents.overlays.shared-nixpkgs
    (final: prev: {
      # Remove once Zotero drops the Wayback Machine fetch (NixOS/nixpkgs#609634).
      zotero = prev.zotero.override {
        fetchurl =
          args:
          prev.fetchurl (
            args
            // prev.lib.optionalAttrs ((args.name or "") == "firefox-onecrl") {
              curlOptsList = [
                "--user-agent"
                "Wget/1.25.0"
              ];
            }
          );
      };

      microsoft-edge = prev.microsoft-edge.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          wrapProgram "$out/bin/microsoft-edge" \
            --set LANGUAGE ja
        '';
      });
    })
  ];
}
