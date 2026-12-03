{ lib, ... }:

let
  name = "Umut Dag";
  email = "umut.dag@ulakhaberlesme.com.tr";
in
{
  git = {
    settings = lib.mkForce {
      user = {
        inherit name email;
      };
    };
  };

  home-manager.enable = true;
}
