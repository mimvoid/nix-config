{ pkgs, lib, ... }:

{
  packages = [
    pkgs.git
    pkgs.lazygit
  ];

  xdg.config.files."git/config".text =
    let
      pager-cmd = "${lib.getExe pkgs.diff-so-fancy} | ${lib.getExe pkgs.less} '--tabs=4' -RFX";
    in
    ''
      [init]
        defaultBranch = "main"

      [user]
        name = "mimvoid"
        email = "mimvoid@proton.me"

      [pager]
        diff = "${pager-cmd}"
        log = "${pager-cmd}"
        show = "${pager-cmd}"

      [interactive]
        diffFilter = "${lib.getExe pkgs.diff-so-fancy} --patch"

      [diff-so-fancy]
        markEmptyLines = false
        stripLeadingSymbols = false

      [gpg]
        format = "opengpg"

      [gpg "opengpg"]
        program = "${lib.getExe pkgs.gnupg}"
    '';

  xdg.config.files."lazygit/config.yml".text = # yaml
    ''
      gui:
        scrollPastBottom: false
        showRandomTip: false
        showListFooter: false
        showPanelJumps: false
        filterMode: fuzzy
        showDivergenceFromBaseBranch: onlyArrow
        statusPanelView: allBranchesLog
      git:
        diffRenderers:
          - command: ${lib.getExe pkgs.diff-so-fancy}
      notARepository: quit
    '';
}
