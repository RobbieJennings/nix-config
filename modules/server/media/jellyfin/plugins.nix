{
  flake.modules.nixos.jellyfin-plugins =
    {
      pkgs,
      ...
    }:
    let
      moonbasePlugin = pkgs.fetchzip {
        url = "https://github.com/Moonfin-Client/Plugin/releases/download/3.2.0/Moonfin.Server-3.2.0.0.zip";
        hash = "sha256-ajeJBq6eLuzXzua9NGGDKbpNeZ38CvgxwDKQ5TwjmL8=";
        stripRoot = false;
      };
      fileTransformationPlugin = pkgs.fetchzip {
        url = "https://github.com/IAmParadox27/jellyfin-plugin-file-transformation/releases/download/3.0.3.0/Release-12.4.0.zip";
        hash = "sha256-L9GFSHvFZ3h4f6Lr6bYSwzen3fMZ/3ZHHhihF0a637E=";
        stripRoot = false;
      };
      openSubtitlesPlugin = pkgs.fetchzip {
        url = "https://github.com/jellyfin/jellyfin-plugin-opensubtitles/releases/download/v25/open-subtitles_25.0.0.0.zip";
        hash = "sha256-If7p65jk2tbRJsKBSKJFrnW8/++MaDcRK0azfc8gco0=";
        stripRoot = false;
      };
      introSkipperPlugin = pkgs.fetchzip {
        url = "https://github.com/intro-skipper/intro-skipper/releases/download/12.0%2Fv12.0.8.0/intro-skipper-v12.0.8.0.zip";
        hash = "sha256-cX7ygtQOhJdvAcVrpMpdxpyOmZMPQeCAExswme5J18A=";
        stripRoot = false;
      };
    in
    {
      _module.args = {
        inherit
          moonbasePlugin
          fileTransformationPlugin
          openSubtitlesPlugin
          introSkipperPlugin
          ;
      };
    };
}
