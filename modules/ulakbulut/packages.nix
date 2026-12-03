{ pkgs }:

with pkgs; [
    # Development
    jdk21_headless
    ollama
    rustc
    uv
    virtualenv

    # Terminal
    zsh
]
