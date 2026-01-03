{
  lib,
  stdenv,
  buildGoModule,
  installShellFiles,
}:
buildGoModule (finalAttrs: {
  pname = "git-remarks";
  version = "0.1.0";
  src = ../.;

  vendorHash = "sha256-gC6FdtjJRyWwexcEdU2enl9LbqF98UIiFCKCwxEE5ZM=";

  nativeBuildInputs = [installShellFiles];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd ${finalAttrs.meta.mainProgram} \
      --bash <($out/bin/${finalAttrs.meta.mainProgram} completion bash) \
      --fish <($out/bin/${finalAttrs.meta.mainProgram} completion fish) \
      --zsh  <($out/bin/${finalAttrs.meta.mainProgram} completion zsh)
  '';

  meta = {
    description = "Personal developer notes attached to Git commits. Branch-scoped, rebase-safe, local-first";
    homepage = "https://github.com/Enigama/git-remarks";
    license = lib.licenses.mit;
    mainProgram = "git-remarks";
  };
})
