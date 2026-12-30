Name:           bloodguard
Version:        %{?_version}%{!?_version:0.1.0}
Release:        1%{?dist}
Summary:        Catch common dangerous actions by coding agents before they run

License:        Apache-2.0
URL:            https://github.com/sendilkumarn/bloodguard
Source0:        bloodguard
Source1:        LICENSE
Source2:        README.md
Source3:        logo.png

%description
A pure-Blood implementation of diffguard that analyses what a shell command
would do and catches common dangerous actions by coding agents (Claude Code,
OpenAI Codex CLI, and Antigravity) before they run. Runs locally with zero
external network calls and no AI model.

%install
install -Dm755 %{SOURCE0} %{buildroot}%{_bindir}/bloodguard
install -Dm644 %{SOURCE1} %{buildroot}%{_datadir}/licenses/%{name}/LICENSE
install -Dm644 %{SOURCE2} %{buildroot}%{_datadir}/doc/%{name}/README.md
install -Dm644 %{SOURCE3} %{buildroot}%{_datadir}/icons/hicolor/512x512/apps/bloodguard.png

%files
%license %{_datadir}/licenses/%{name}/LICENSE
%doc %{_datadir}/doc/%{name}/README.md
%{_bindir}/bloodguard
%{_datadir}/icons/hicolor/512x512/apps/bloodguard.png

%changelog
* Wed Dec 30 2026 Sendil Kumar N - 0.1.0-1
- Initial RPM package for bloodguard
