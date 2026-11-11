{ pkgs, inputs, ... }:

{
  imports = [
    inputs.nixvim.homeModules.nixvim
  ];

  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    globals.mapleader = " ";

    opts = {
      number = true;         # Show line numbers
      relativenumber = true; # Show relative line numbers
      shiftwidth = 2;        # Tab width
      smartindent = true;
    };

    colorschemes.catppuccin = {
      enable = true;
      settings = {
        transparent_background = true;
      };
    };

    plugins = {
      lualine.enable = true;   # Bottom status bar
      telescope.enable = true; # Fuzzy finder
      markdown-preview = {
        enable = true;
      };

      treesitter = {
        enable = true;
        settings.highlight.enable = true;
      };

      lsp = {
        enable = true;
        servers = {
          pyright.enable = true;       # Python
          jdtls.enable = true;         # Java
          clangd.enable = true;        # C/C++
	  rust_analyzer = {
	    enable = true;
	    installCargo = true;
	    installRustc = true;
	  };
          nil_ls.enable = true;        # Nix (since you already have nil installed)
        };
      };

      cmp = {
        enable = true;
        settings = {
          autoEnableSources = true;
          sources = [
            { name = "nvim_lsp"; } # Show suggestions from the LSPs above
            { name = "buffer"; }   # Show suggestions from text in the current file
          ];
          mapping = {
            "<CR>" = "cmp.mapping.confirm({ select = true })"; # Enter confirms selection
            "<Tab>" = "cmp.mapping.select_next_item()";        # Tab goes down
            "<S-Tab>" = "cmp.mapping.select_prev_item()";      # Shift+Tab goes up
          };
        };
      };
    };
    keymaps = [
      {
        mode = "n"; # Normal mode
        key = "<leader>m"; # Space + m
        action = "<cmd>MarkdownPreviewToggle<CR>";
      }
    ];
  };

  home.packages = with pkgs; [
    gcc       # Required for TreeSitter compiler extensions
    neovide   # A beautiful graphical user interface for Neovim

    nil       # Language Server
    statix    # Code Lints
    deadnix   # Code cleaner
    alejandra # Strict code formatter

    luarocks
    typescript

    gdu
  ];
}
