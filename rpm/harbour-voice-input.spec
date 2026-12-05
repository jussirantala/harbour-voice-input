Name:       harbour-voice-input
Summary:    Voice input for Sailfish OS: voice typing for the keyboard and Fingerterm (via Speech Note)
Version:    0.1.1
Release:    1
Group:      System/Libraries
License:    BSD-3-Clause AND MIT
BuildArch:  noarch
URL:        https://github.com/jussirantala/harbour-voice-input
Source0:    %{name}-%{version}.tar.gz
Obsoletes:  sailfish-voice-input < 0.1.0-9
Requires:   jolla-keyboard
Requires:   nemo-qml-plugin-dbus-qt5
Requires:   python3-base
Recommends: harbour-dsnote

%define layoutdir %{_datadir}/maliit/plugins/com/jolla/layouts

%description
Adds "English (voice)" and "Suomi (puhe)" keyboard layouts with a microphone key, and a
microphone button to Fingerterm's built-in keyboard. Speech is recognised
offline by Speech Note (harbour-dsnote) through its D-Bus API.

%prep
%setup -q -n %{name}-%{version}

%build

%install
rm -rf %{buildroot}
install -D -m 644 keyboard/en_voice.qml %{buildroot}%{layoutdir}/en_voice.qml
install -D -m 644 keyboard/layouts_en_voice.conf %{buildroot}%{layoutdir}/layouts_en_voice.conf
install -D -m 644 keyboard/fi_voice.qml %{buildroot}%{layoutdir}/fi_voice.qml
install -D -m 644 keyboard/layouts_fi_voice.conf %{buildroot}%{layoutdir}/layouts_fi_voice.conf
install -D -m 644 keyboard/voice/MicKey.qml %{buildroot}%{layoutdir}/voice/MicKey.qml
install -D -m 644 qml/SpeechClient.qml %{buildroot}%{layoutdir}/voice/SpeechClient.qml
install -D -m 644 fingerterm/MicButton.qml %{buildroot}%{_datadir}/%{name}/fingerterm/MicButton.qml
install -D -m 644 qml/SpeechClient.qml %{buildroot}%{_datadir}/%{name}/fingerterm/SpeechClient.qml
install -D -m 755 fingerterm/harbour-voice-input-fingerterm %{buildroot}%{_bindir}/harbour-voice-input-fingerterm

%post
%{_bindir}/harbour-voice-input-fingerterm apply || :

%preun
if [ $1 -eq 0 ]; then
    %{_bindir}/harbour-voice-input-fingerterm revert || :
fi

# Re-add the button when Fingerterm is upgraded (the upgrade replaces Main.qml).
%triggerin -- fingerterm
%{_bindir}/harbour-voice-input-fingerterm apply || :

# Upgrading from the old sailfish-voice-input package: its %preun removes the Fingerterm
# button after our %post added it, so add it again once the old package is gone.
%triggerpostun -- sailfish-voice-input
%{_bindir}/harbour-voice-input-fingerterm apply || :

%files
%defattr(-,root,root,-)
%{layoutdir}/en_voice.qml
%{layoutdir}/layouts_en_voice.conf
%{layoutdir}/fi_voice.qml
%{layoutdir}/layouts_fi_voice.conf
%{layoutdir}/voice
%{_datadir}/%{name}
%{_bindir}/harbour-voice-input-fingerterm
