{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  cups,
  pappl,
  libcupsfilters,
  libppd,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pappl-retrofit";
  version = "1.0b3";

  src = fetchFromGitHub {
    owner = "OpenPrinting";
    repo = "pappl-retrofit";
    rev = finalAttrs.version;
    hash = "sha256-aK2r/z0XSqHjiIyvfLoOA4Bl13x4U3TYA5msqJ8u4OY=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    cups
    pappl
    libcupsfilters
    libppd
  ];

  meta = with lib; {
    description = "PPD/Classic CUPS driver retro-fit Printer Application Library";
    homepage = "https://github.com/OpenPrinting/pappl-retrofit";
    license = licenses.asl20;
    platforms = platforms.linux;
  };
})
