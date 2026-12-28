# Usa a biblioteca de diferenças que já vem no Windows (msdelta.dll).
if (-not ('LetrasVivas.Delta' -as [type])) {
    Add-Type -Namespace LetrasVivas -Name Delta -MemberDefinition @'
[System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)]
public struct Entrada { public System.IntPtr Inicio; public System.UIntPtr Tamanho; public int Editavel; }

[System.Runtime.InteropServices.DllImport("msdelta.dll", CharSet = System.Runtime.InteropServices.CharSet.Unicode, SetLastError = true)]
public static extern bool ApplyDeltaW(long opcoes, string original, string diferenca, string destino);

[System.Runtime.InteropServices.DllImport("msdelta.dll", CharSet = System.Runtime.InteropServices.CharSet.Unicode, SetLastError = true)]
public static extern bool CreateDeltaW(long tipos, long ligar, long desligar, string original, string modificado,
    string opcoesOriginal, string opcoesModificado, Entrada globais, System.IntPtr data, uint soma, string diferenca);

public static void Aplicar(string original, string diferenca, string destino) {
    if (!ApplyDeltaW(0, original, diferenca, destino))
        throw new System.ComponentModel.Win32Exception(System.Runtime.InteropServices.Marshal.GetLastWin32Error());
}

// 0xF: programas de 32 e 64 bits. 0x20000: aceita arquivos com mais de 32 MB.
public static void Criar(string original, string modificado, string diferenca) {
    if (!CreateDeltaW(0xF, 0x20000, 0, original, modificado, null, null, new Entrada(), System.IntPtr.Zero, 0, diferenca))
        throw new System.ComponentModel.Win32Exception(System.Runtime.InteropServices.Marshal.GetLastWin32Error());
}
'@
}

function Get-Soma([string]$Arquivo) {
    (Get-FileHash -LiteralPath $Arquivo -Algorithm SHA256).Hash.ToLowerInvariant()
}
