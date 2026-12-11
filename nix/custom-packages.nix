{ pkgs }:
let
  lazygitConfig = pkgs.writeText ".lazygit-config" ''
    git:
      diffRenderers:
        - command: ${pkgs.delta}/bin/delta -s --dark --paging=never
    os:
      edit: 'dev -- {{filename}}'
      editAtLine: 'dev +{{line}} -- {{filename}}'
      editAtLineAndWait: 'dev +{{line}} {{filename}}'
      openDirInEditor: 'dev -- {{dir}}'
      editInTerminal: true
  '';
in
{
  lazygit = pkgs.writeShellScriptBin "lazygit" ''
    ${pkgs.lazygit}/bin/lazygit -ucf "${lazygitConfig}" "$@"
  '';

  # Wrap the Roslyn language server with a specific .NET SDK on PATH.
  roslynLs = netPkg:
    pkgs.writers.writeBashBin "Microsoft.CodeAnalysis.LanguageServer"
      {
        makeWrapperArgs = [
          "--prefix"
          "PATH"
          ":"
          "${pkgs.lib.makeBinPath [ netPkg ]}"
        ];
      }
      ''
        ${pkgs.roslyn-ls}/bin/Microsoft.CodeAnalysis.LanguageServer "$@"
      '';
}
