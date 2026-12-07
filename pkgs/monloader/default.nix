{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:

buildGoModule (finalAttrs: {
  pname = "monloader";
  version = "1.15.0";

  src = fetchFromGitHub {
    owner = "monbooru";
    repo = "monloader";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AVX5NjgGPbw9MF3n10jwELn7gz32SfwuBEXGFVIInZY=";
  };

  vendorHash = "sha256-Tfej+Mdrfe029FSo5On77AkEHhtgCQBK4vPfKvd7dOI=";

  meta = {
    description = "Online media downloader for monbooru";
    mainProgram = "monloader";
    homepage = "https://github.com/monbooru/monloader";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ mimvoid ];
  };
})
