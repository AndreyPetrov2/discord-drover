program UpdaterProbe;

{$APPTYPE CONSOLE}

uses
  Winapi.Windows,
  System.SysUtils;

var
  expected: string;
begin
  // Read the expectation before Drover adds its Chromium switch.
  expected := ParamStr(1);
  if LoadLibraryW(PWideChar(ExtractFilePath(ParamStr(0)) + 'drover.dll')) = 0 then
    RaiseLastOSError;

  if System.SysUtils.GetEnvironmentVariable('ALL_PROXY') <> expected then
  begin
    WriteLn('FAIL: unexpected ALL_PROXY');
    Halt(1);
  end;
end.
