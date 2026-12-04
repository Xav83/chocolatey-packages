import-module chocolatey-au

# Deprecated: google-chat-electron is archived upstream ("no longer maintained", last release 2.20.0,
# 2022-11-27) and replaced by google-chat-tauri, packaged here as 'google-chat-tauri'. This package
# is now empty, with a dependency on 'google-chat-tauri', so that 'choco upgrade' moves its users
# to the new app.
#
# No new release will come: the version below is fixed, so a normal run never finds an update. The
# deprecated package is published with a forced run ('[AU unofficial-Google-Chat-Electron]' in the
# commit message), which adds a fix version (2.20.0.<date>).

function global:au_SearchReplace { @{} }   # nothing to update: the package has no install script

function global:au_GetLatest {
    return @{ Version = '2.20.0' }
}

update -ChecksumFor none
