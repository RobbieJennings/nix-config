{
  inputs,
  ...
}:
{
  perSystem =
    {
      self',
      system,
      ...
    }:
    {
      checks.pre-commit-check = inputs.pre-commit-hooks.lib.${system}.run {
        src = ../../.;
        hooks = {
          nixfmt.enable = true;
          statix.enable = true;
          nil.enable = true;
          deadnix.enable = true;
          flake-checker.enable = true;
          options-docs = {
            enable = true;
            name = "options-docs";
            entry = "${self'.packages.update-options-docs}/bin/update-options-docs";
            language = "system";
            pass_filenames = false;
          };
        };
      };
    };
}
