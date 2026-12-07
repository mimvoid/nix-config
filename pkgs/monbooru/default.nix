{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:

buildGoModule (finalAttrs: {
  pname = "monbooru";
  version = "1.25.0";

  src = fetchFromGitHub {
    owner = "monbooru";
    repo = "monbooru";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sIcuiajCFsxGU2KEBup8uxbBAJdqNVEXdHJm2nlUkoM=";
  };

  vendorHash = "sha256-7529npSBAB8bgDDCYzfnwHbQthx8ZxF0LN3v83cOaFQ=";

  meta = {
    description = "Self-hosted, booru-style gallery for a personal image collection";
    mainProgram = "monbooru";
    homepage = "https://github.com/monbooru/monbooru";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ mimvoid ];
  };
})
