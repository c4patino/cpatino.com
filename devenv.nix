{pkgs, ...}: {
  languages = {
    javascript = {
      enable = true;
      npm.enable = true;
      pnpm.enable = true;
    };
    nix.enable = true;
    typescript.enable = true;
  };

  packages = with pkgs; [
    alejandra
    prettier
  ];

  process.manager.implementation = "mprocs";
  processes = {
    astro-frontend.exec = "pnpm run dev";
  };

  tasks = {
    "web:install" = {
      exec = "pnpm install";
      before = ["devenv:enterShell"];
    };

    "web:lint" = {
      exec = "pnpm run lint";
      after = ["web:install"];
    };
    "web:typecheck" = {
      exec = "pnpm run typecheck";
      after = ["web:install"];
    };
    "web:test" = {
      exec = "pnpm run test";
      after = ["web:install"];
    };
    "web:build" = {
      exec = "pnpm run build";
      after = ["web:install"];
    };
  };
}
