{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  pappl,
  libcupsfilters,
  libppd,
  cups-filters,
  pappl-retrofit,
  cups,
  ghostscript,
  avahi,
  gnutls,
  libjpeg,
  libpng,
  libtiff,
  zlib,
  libusb1,
  pam,
  qpdf,
}:

stdenv.mkDerivation {
  pname = "ghostscript-printer-app";
  version = "unstable-2026-12-19";

  src = fetchFromGitHub {
    owner = "OpenPrinting";
    repo = "ghostscript-printer-app";
    rev = "c25cd88d696a56d59c53f146bf60018987334665";
    hash = "sha256-pm/WV14eBcnvX/wUx9YiwhRw7jPbx00nli3ICSYyxN4=";
  };

  nativeBuildInputs = [
    makeWrapper
  ];

  buildInputs = [
    pappl
    libcupsfilters
    libppd
    cups-filters
    pappl-retrofit
    cups
    ghostscript
    avahi
    gnutls
    libjpeg
    libpng
    libtiff
    zlib
    libusb1
    pam
    qpdf
  ];

  buildPhase = ''
    runHook preBuild

    $CC -O2 -o ghostscript-printer-app ghostscript-printer-app.c \
      -I. \
      -I${lib.getDev pappl}/include \
      -I${lib.getDev libcupsfilters}/include \
      -I${lib.getDev libppd}/include \
      -I${lib.getDev cups-filters}/include \
      -I${lib.getDev pappl-retrofit}/include \
      -I${lib.getDev cups}/include \
      -lpappl -lppd -lcupsfilters -lpappl-retrofit \
      -ldl -lpthread -lcups \
      -lavahi-common -lavahi-client -lgnutls \
      -ljpeg -lpng16 -ltiff -lz -lm \
      -lusb-1.0 -lpam -lqpdf -lstdc++

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/libexec $out/bin $out/share/ghostscript-printer-app
    cp ghostscript-printer-app $out/libexec/ghostscript-printer-app
    if [ -f testpage.ps ]; then
      cp testpage.ps $out/share/ghostscript-printer-app/
    fi

    makeWrapper $out/libexec/ghostscript-printer-app $out/bin/ghostscript-printer-app \
      --set-default TESTPAGE_DIR "$out/share/ghostscript-printer-app" \
      --suffix PPD_PATHS : "/run/current-system/sw/share/ppd:/usr/share/ppd:/usr/lib/cups/driver:/var/lib/ghostscript-printer-app/ppd" \
      --prefix PATH : "${
        lib.makeBinPath [
          ghostscript
          cups
          cups-filters
        ]
      }"

    runHook postInstall
  '';

  meta = {
    description = "Printer Application for printers supported by Ghostscript drivers and CUPS filters";
    homepage = "https://github.com/OpenPrinting/ghostscript-printer-app";
    license = lib.licenses.asl20;
    mainProgram = "ghostscript-printer-app";
    platforms = lib.platforms.linux;
  };
}
