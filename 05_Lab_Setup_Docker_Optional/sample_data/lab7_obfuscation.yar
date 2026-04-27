/*
 * lab7_obfuscation.yar
 *
 * YARA rule for the obfuscated-PowerShell family demonstrated in
 * lab7_obfuscated.ps1. Targets *behavioural* patterns (encoded
 * commands, IEX cradles, split-and-concat cmdlets, WMI persistence)
 * — NOT the benign placeholder strings.
 *
 * MITRE ATT&CK: T1059.001 PowerShell · T1027 Obfuscated Files
 *
 * Quick test:
 *   yara lab7_obfuscation.yar lab7_malware_static_powershell/lab7_obfuscated.ps1
 *
 * Author: SECPlayground · v3.1
 */

rule PowerShell_Obfuscation_Multi_Technique
{
    meta:
        description = "PowerShell scripts combining multiple obfuscation techniques"
        author      = "SECPlayground v3.1"
        date        = "2026-04-26"
        reference   = "https://attack.mitre.org/techniques/T1059/001/"
        severity    = "medium"

    strings:
        // Layer 1 — base64 EncodedCommand pattern
        $enc_flag    = "-EncodedCommand" nocase ascii wide
        $b64_blob    = /[A-Za-z0-9+\/]{80,}={0,2}/ ascii

        // Layer 2 — split-and-concat cmdlet reassembly
        $split_iex   = /\$\w+\s*=\s*['"](I|Inv|Invo)['"]\s*[;\r\n]/ ascii
        $split_write = /\$\w+\s*=\s*['"](Wri|Write-)['"]\s*[;\r\n]/ ascii
        $concat_exec = /Invoke-Expression\s*\(?\s*\$\w+\s*\+\s*\$\w+/ nocase ascii

        // Layer 3 — reversed-string + index trick
        $reverse_idx = /-join\s+\$\w+\[\s*\$\w+\.Length\s*\.\.\s*0\s*\]/ nocase ascii

        // Layer 4 — IEX download cradle
        $cradle      = /IEX\s*\(?\s*\(?\s*New-Object\s+Net\.WebClient\s*\)?\s*\.DownloadString/ nocase ascii

        // Layer 5 — WMI persistence
        $wmi_persist = /Register-WmiEvent[^\n]{1,200}__InstanceCreationEvent/ nocase ascii

        // PowerShell file marker — keeps us off random files
        $ps_marker   = /\$\w+\s*=/ ascii

    condition:
        filesize < 200KB
        and $ps_marker
        and (
            (#enc_flag > 0 and #b64_blob > 0)
            or ($cradle and #ps_marker > 2)
            or $wmi_persist
            or (any of ($split_iex, $split_write) and $concat_exec)
            or $reverse_idx
            or 2 of them
        )
}
