{进程监控服务单元}
unit ProcessMonitor;
interface

uses
  System.Classes, System.SysUtils, Winapi.Windows
  , System.Win.Registry,winapi.TlHelp32
  ;

type
  TProcessMonitor = class(TThread)
  private
    FBlockList: TStringList;
    FCheckInterval: Integer;
    procedure LoadBlockList;
    procedure KillBlockedProcess(const ProcessName: string);
    function IsProcessRunning(const ProcessName: string): Boolean;
  protected
    procedure Execute; override;
  public
    constructor Create;
    destructor Destroy; override;
  end;

implementation

{ TProcessMonitor }

constructor TProcessMonitor.Create;
begin
  inherited Create(True);
  FBlockList := TStringList.Create;
  FCheckInterval := 2000; // 2秒检查一次
  LoadBlockList;
end;

destructor TProcessMonitor.Destroy;
begin
  FBlockList.Free;
  inherited;
end;

procedure TProcessMonitor.LoadBlockList;
var
  Reg: TRegistry;
  BlockList: TStringList;
begin
  Reg := TRegistry.Create;
  BlockList := TStringList.Create;
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly('\Software\ProcessManager') then
    begin
      if Reg.ValueExists('BlockList') then
      begin
        BlockList.CommaText := Reg.ReadString('BlockList');
        FBlockList.Assign(BlockList);
      end;
      Reg.CloseKey;
    end;
  finally
    BlockList.Free;
    Reg.Free;
  end;
end;

function TProcessMonitor.IsProcessRunning(const ProcessName: string): Boolean;
var
  SnapShot: THandle;
  ProcessEntry: TProcessEntry32;
begin
  Result := False;
  SnapShot := CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
  if SnapShot <> INVALID_HANDLE_VALUE then
  begin
    try
      ProcessEntry.dwSize := SizeOf(ProcessEntry);
      if Process32First(SnapShot, ProcessEntry) then
      begin
        repeat
          if SameText(ProcessEntry.szExeFile, ProcessName) then
          begin
            Result := True;
            Break;
          end;
        until not Process32Next(SnapShot, ProcessEntry);
      end;
    finally
      CloseHandle(SnapShot);
    end;
  end;
end;

procedure TProcessMonitor.KillBlockedProcess(const ProcessName: string);
var
  SnapShot: THandle;
  ProcessEntry: TProcessEntry32;
  ProcessHandle: THandle;
begin
  SnapShot := CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
  if SnapShot <> INVALID_HANDLE_VALUE then
  begin
    try
      ProcessEntry.dwSize := SizeOf(ProcessEntry);
      if Process32First(SnapShot, ProcessEntry) then
      begin
        repeat
          if SameText(ProcessEntry.szExeFile, ProcessName) then
          begin
            ProcessHandle := OpenProcess(PROCESS_TERMINATE, False, 
                                        ProcessEntry.th32ProcessID);
            if ProcessHandle <> 0 then
            begin
              try
                TerminateProcess(ProcessHandle, 0);
                // 记录日志或通知
              finally
                CloseHandle(ProcessHandle);
              end;
            end;
          end;
        until not Process32Next(SnapShot, ProcessEntry);
      end;
    finally
      CloseHandle(SnapShot);
    end;
  end;
end;

procedure TProcessMonitor.Execute;
var
  I: Integer;
begin
  while not Terminated do
  begin
    // 检查并终止被阻止的进程
    for I := 0 to FBlockList.Count - 1 do
    begin
      if IsProcessRunning(FBlockList[I]) then
      begin
        KillBlockedProcess(FBlockList[I]);
      end;
    end;
    
    // 重新加载阻止列表（以防在运行时被修改）
    LoadBlockList;
    
    // 等待下一次检查
    Sleep(FCheckInterval);
  end;
end;

end.