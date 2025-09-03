#
# spec file for package eggshell
#
# Copyright (c) 2025 EGGSHELL Project
#
# All modifications and additions to the file contributed by third parties
# remain the property of their copyright owners, unless otherwise agreed
# upon. The license for this file, and modifications and additions to the
# file, is the same license as for the pristine package itself (unless the
# license for the pristine package is not an Open Source License, in which
# case the license is the MIT License). An "Open Source License" is a
# license that conforms to the Open Source Definition (Version 1.9)
# published by the Open Source Initiative.

Name:           eggshell
Version:        2.0.0
Release:        1%{?dist}
Summary:        Modern educational desktop environment with VR/AR integration
License:        MIT
Group:          System/GUI/Desktops
URL:            https://eggshell-desktop.org
Source0:        %{name}-%{version}.tar.gz
BuildRoot:      %{_tmppath}/%{name}-%{version}-build

# Build requirements
BuildRequires:  cmake >= 3.16
BuildRequires:  gcc-c++
BuildRequires:  qt6-base-devel >= 6.2
BuildRequires:  qt6-declarative-devel >= 6.2
BuildRequires:  qt6-multimedia-devel >= 6.2
BuildRequires:  qt6-speech-devel >= 6.2
BuildRequires:  qt6-websockets-devel >= 6.2
BuildRequires:  qt6-tools-devel
BuildRequires:  pkgconfig
BuildRequires:  libudev-devel
BuildRequires:  desktop-file-utils
BuildRequires:  hicolor-icon-theme

# Runtime requirements
Requires:       qt6-base >= 6.2
Requires:       qt6-declarative >= 6.2
Requires:       qt6-multimedia >= 6.2
Requires:       qt6-speech >= 6.2
Requires:       qt6-websockets >= 6.2
Requires:       python3 >= 3.8
Requires:       python3-pip
Requires:       python3-PyQt6
Requires:       python3-requests
Requires:       python3-websockets

# Optional VR support
Suggests:       openvr-devel
Suggests:       steamvr
Suggests:       python3-openvr

# Audio and accessibility
Recommends:     pulseaudio
Recommends:     espeak-ng
Recommends:     festival

%description
EGGSHELL is a modern, Android-inspired desktop environment specifically 
designed for educational use. It features:

- Android-like mobile interface optimized for kids
- Voice control and speech recognition
- Full VR/AR integration with Helyxium universal VR platform
- Comprehensive accessibility features for hearing impaired
- Dynamic wallpapers and modern UI effects
- Integrated Elemental Genius educational platform
- Multi-language support

Perfect for schools, educational institutions, and home learning environments.

%description -l es
EGGSHELL es un entorno de escritorio moderno inspirado en Android diseñado
específicamente para uso educativo con integración VR/AR y características
de accesibilidad completas.

%description -l fr
EGGSHELL est un environnement de bureau moderne inspiré d'Android conçu
spécifiquement pour un usage éducatif avec intégration VR/AR et
fonctionnalités d'accessibilité complètes.

%description -l de
EGGSHELL ist eine moderne, Android-inspirierte Desktop-Umgebung, die
speziell für den Bildungsbereich mit VR/AR-Integration und umfassenden
Barrierefreiheitsfunktionen entwickelt wurde.

%prep
%setup -q

%build
mkdir -p build
cd build
%cmake .. \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=%{_prefix} \
    -DCMAKE_INSTALL_BINDIR=%{_bindir} \
    -DCMAKE_INSTALL_DATAROOTDIR=%{_datarootdir}

%make_build

%install
cd build
%make_install

# Validate desktop file
desktop-file-validate %{buildroot}%{_datadir}/applications/eggshell.desktop

# Create additional directories
mkdir -p %{buildroot}%{_sysconfdir}/eggshell
mkdir -p %{buildroot}%{_localstatedir}/lib/eggshell
mkdir -p %{buildroot}%{_localstatedir}/log/eggshell

# Install systemd user service (optional)
mkdir -p %{buildroot}%{_userunitdir}
cat > %{buildroot}%{_userunitdir}/eggshell.service << 'EOF'
[Unit]
Description=EGGSHELL Desktop Environment
After=graphical-session.target
Wants=graphical-session.target

[Service]
Type=simple
ExecStart=%{_bindir}/eggshell
Restart=on-failure
RestartSec=5
Environment=QT_QPA_PLATFORM=xcb

[Install]
WantedBy=default.target
EOF

%post
# Update icon cache
/usr/bin/gtk-update-icon-cache -q %{_datadir}/icons/hicolor &>/dev/null || :

# Update desktop database
/usr/bin/update-desktop-database &>/dev/null || :

# Install Helyxium Python dependencies
/usr/bin/pip3 install --user openvr pyusb websockets 2>/dev/null || true

%postun
# Update icon cache
/usr/bin/gtk-update-icon-cache -q %{_datadir}/icons/hicolor &>/dev/null || :

# Update desktop database
/usr/bin/update-desktop-database &>/dev/null || :

%files
%defattr(-,root,root)
%doc README.md
%license LICENSE
%{_bindir}/eggshell
%{_datadir}/applications/eggshell.desktop
%{_datadir}/icons/hicolor/256x256/apps/eggshell.png
%{_datadir}/eggshell/
%{_userunitdir}/eggshell.service
%dir %{_sysconfdir}/eggshell
%dir %{_localstatedir}/lib/eggshell
%dir %{_localstatedir}/log/eggshell

%changelog
* Tue Jan 14 2025 EGGSHELL Project <support@eggshell-desktop.org> - 2.0.0-1
- Initial release of EGGSHELL 2.0
- Android-inspired mobile interface for kids
- Full VR/AR integration with Helyxium
- Voice control and accessibility features
- Modern UI with dynamic wallpapers
- Elemental Genius educational platform integration

* Mon Jan 13 2025 EGGSHELL Project <support@eggshell-desktop.org> - 1.9.0-1
- Beta release with major UI overhaul
- Added Helyxium VR platform integration
- Implemented voice control system
- Added accessibility visual indicators
- New dynamic wallpaper system

* Sun Jan 12 2025 EGGSHELL Project <support@eggshell-desktop.org> - 1.0.0-1
- Initial stable release
- Basic desktop environment functionality
- Windows 11-style interface
- Elemental Genius integration