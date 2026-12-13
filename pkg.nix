{
  lib,
  stdenv,
  buildGoApplication,
  go,
  version,
  src,
  file,
  buildPackages,
  removeReferencesTo,
  installShellFiles,
  asciidoctor,
}:

buildGoApplication {
  pname = "pistol";
  inherit version src;
  modules = ./gomod2nix.toml;

  # gomod2nix's buildGoApplication derives GOOS/GOARCH from `buildPackages.go`
  # by default. Passing `go` explicitly gets the target's GOOS/GOARCH, while
  # nativeBuildInputs splicing still runs the build machine's Go. See:
  # https://github.com/nix-community/gomod2nix/blob/1201ddd1279c35497754f016ef33d5e060f3da8d/builder/default.nix#L507
  inherit go;

  subPackages = [ "cmd/pistol" ];
  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${version}"
  ];

  # No tests
  doCheck = false;

  buildInputs = [
    file
  ];

  nativeBuildInputs = [
    installShellFiles
    asciidoctor
  ]
  ++ lib.optionals stdenv.hostPlatform.isStatic [
    removeReferencesTo
  ];

  NIX_LDFLAGS = lib.optionalString stdenv.hostPlatform.isStatic "-lz";

  tags = lib.optionals stdenv.hostPlatform.isStatic [
    "EMBED_MAGIC_DB"
  ];

  preBuild = lib.optionalString stdenv.hostPlatform.isStatic ''
    cp ${file}/share/misc/magic.mgc ./cmd/pistol/magic.mgc
  '';

  postInstall = ''
    asciidoctor -b manpage -d manpage README.adoc
    installManPage pistol.1
  '';

  postFixup = lib.optionalString stdenv.hostPlatform.isStatic ''
    # Remove unnecessary references to zlib.
    rm -r $out/nix-support
    # Remove more unnecessary references which I don't know the source of
    # which. I guess they are due to features of some go modules I don't
    # use.
    remove-references-to -t ${buildPackages.mailcap} $out/bin/pistol
    remove-references-to -t ${buildPackages.iana-etc} $out/bin/pistol
    remove-references-to -t ${buildPackages.tzdata} $out/bin/pistol
    remove-references-to -t ${file} $out/bin/pistol
  '';

  meta = {
    description = "General purpose file previewer designed for Ranger, Lf to make scope.sh redundant";
    homepage = "https://github.com/doronbehar/pistol";
    license = lib.licenses.mit;
  };
}
