def write-osc52 []: [any -> nothing] {
    encode base64 | collect {|payload|
        print --raw --no-newline $"(ansi osc)52;c;($payload)(char bel)"
    }
}

def --wrapped copy-backend [backend: string, ...args: string]: [any -> binary] {
    let data = $in
    if (which $"^($backend)" | is-empty) {
        error make {msg: $"copy: required command '($backend)' was not found"}
    }

    try {
        $data | run-external $backend ...$args | into binary
    } catch {|err|
        error make {msg: $"copy: ($backend) failed", inner: [$err.details]}
    }
}

def copy-local-file [os: string, file: string]: [nothing -> nothing] {
    match $os {
        macos => {
            copy-backend /usr/bin/osascript -l JavaScript -e r#'
                ObjC.import('AppKit');
                function run([file]) {
                    const pasteboard = $.NSPasteboard.generalPasteboard;
                    const url = $.NSURL.fileURLWithPath(file);
                    const urlType = 'public.file-url';
                    const filesType = 'NSFilenamesPboardType';
                    pasteboard.declareTypesOwner([urlType, filesType], null);
                    if (!pasteboard.setStringForType(url.absoluteString, urlType) ||
                        !pasteboard.setPropertyListForType([file], filesType)) {
                        throw Error('Could not write the file to the pasteboard');
                    }
                }
            '# $file | ignore
        }
        windows => {
            with-env {NU_COPY_FILE: $file} {
                copy-backend powershell.exe -NoProfile -NonInteractive -STA -Command r#'$ErrorActionPreference = 'Stop'; Set-Clipboard -LiteralPath $env:NU_COPY_FILE'# | ignore
            }
        }
        linux => {
            let uri = $"file://($file | url encode)"
            $"($uri)\r\n" | copy-backend wl-copy --type text/uri-list | ignore
        }
    }
}

def copy-local-text [os: string]: [binary -> nothing] {
    let data = $in
    match $os {
        macos => { $data | copy-backend pbcopy | ignore }
        windows => {
            let utf16 = ($data | copy-backend powershell.exe -NoProfile -NonInteractive -Command r#'
                $ErrorActionPreference = 'Stop'
                $utf8 = [Text.UTF8Encoding]::new($false, $true)
                $reader = [IO.StreamReader]::new([Console]::OpenStandardInput(), $utf8, $false)
                $bytes = [Text.Encoding]::Unicode.GetBytes($reader.ReadToEnd())
                [Console]::OpenStandardOutput().Write($bytes, 0, $bytes.Length)
            '#)
            $utf16 | copy-backend clip.exe | ignore
        }
        linux => { $data | copy-backend wl-copy --type 'text/plain;charset=utf-8' | ignore }
    }
}

# Copy piped text or an existing file to the clipboard.
# With both text and a filename, stage a temporary file for pasting. The file
# stays in the system temp directory until OS or manual cleanup.
# Over SSH, send only the contents via OSC 52 (requires terminal support).
export def copy [file?: string]: [nothing -> nothing, string -> nothing, binary -> nothing] {
    let data = (default [] | into binary)
    let has_input = ($data != [])
    let os = $nu.os-info.name
    let ssh = ([$env.SSH_CONNECTION? $env.SSH_CLIENT? $env.SSH_TTY?] | any {|value| not ($value | is-empty) })

    if not $has_input and $file == null {
        error make {msg: 'copy: pipe in text or provide a file path'}
    }
    if not $ssh and ($os not-in [macos windows linux]) {
        error make {msg: $"copy: no local clipboard backend for ($os)"}
    }

    if not $has_input {
        let source = ($file | path expand --no-symlink)
        if (($source | path expand) | path type) != 'file' {
            error make {msg: $"copy: not an existing file: ($file)"}
        }
        if $ssh {
            open --raw $source | write-osc52
        } else {
            copy-local-file $os $source
        }
        return
    }

    if $file != null {
        let invalid = ($file in ['' '.' '..'] or $file =~ r#'[/\\\x00]'#)
        let invalid_windows = ($os == 'windows' and $file =~ r#'(?i)[\x00-\x1f<>:"|?*]|[. ]$|^(con|prn|aux|nul|conin\$|conout\$|com[1-9¹²³]|lpt[1-9¹²³]) *(\.|$)'#)
        if $invalid or $invalid_windows {
            error make {msg: $"copy: expected a single valid filename for piped text: ($file)"}
        }
    }

    if $ssh {
        $data | write-osc52
    } else if $file == null {
        $data | copy-local-text $os
    } else {
        let directory = (mktemp --directory --tmpdir nu-copy.XXXXXXXX)
        let staged = ($directory | path join $file)
        try {
            $data | save --raw $staged
            copy-local-file $os $staged
        } catch {|err|
            try {
                rm --permanent --recursive --force $directory
            } catch {|cleanup|
                error make {msg: $"copy: failed to remove temporary directory ($directory)", inner: [$err.details $cleanup.details]}
            }
            error make $err
        }
    }
}
