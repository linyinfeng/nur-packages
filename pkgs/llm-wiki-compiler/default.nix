{
  lib,
  coreutils,
  fetchFromGitHub,
  buildNpmPackage,
  nix-update-script,
}:

buildNpmPackage rec {
  pname = "llm-wiki-compiler";
  version = "1.8.0";

  src = fetchFromGitHub {
    owner = "atomicstrata";
    repo = "llm-wiki-compiler";
    rev = "v${version}";
    hash = "sha256-PxDfWLlp9VsdhvEVdlX7Jpglze1MvTuo/fhPxww2haA=";
  };

  npmDepsHash = "sha256-CP9GxOiXRZhi9nwfZUGxBoWRU5qUcsZTtPMW1tR40yI=";

  postPatch = ''
    cp ${./package-lock.json} package-lock.json
  '';

  npmBuildScript = "build";

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin $out/lib/node_modules/llm-wiki-compiler
    cp -r . $out/lib/node_modules/llm-wiki-compiler/
    ln -s "$out/lib/node_modules/llm-wiki-compiler/dist/cli.js" "$out/bin/llmwiki"
    runHook postInstall
  '';

  passthru = {
    updateScriptEnabled = true;
    # Upstream switched to bun.lock in 1.6.0 and defines `"prepare": "husky"`.
    # TODO: remove the env wrapper once nix-update passes --ignore-scripts
    # when generating npm lockfiles (or upstream restores package-lock.json).
    updateScript = [
      (lib.getExe' coreutils "env")
      "npm_config_ignore_scripts=true"
    ]
    ++ nix-update-script {
      attrPath = pname;
      extraArgs = [ "--generate-lockfile" ];
    };
  };

  meta = {
    description = "Compile your knowledge base into a single-page LLM context";
    homepage = "https://github.com/atomicstrata/llm-wiki-compiler";
    license = lib.licenses.mit;
    mainProgram = "llmwiki";
    maintainers = with lib.maintainers; [ yinfeng ];
  };
}
