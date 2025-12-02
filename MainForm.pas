{主窗体单元}
unit MainForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, 
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.Grids, System.Win.Registry,
  Vcl.Menus, System.ImageList, Vcl.ImgList, Vcl.ToolWin, System.UITypes
  ,upxTrayIconForm,ProcessMonitor2
  ;

type
  TProcessManagerForm = class(upxTrayIconForm.TTrayIconForm{TForm})
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    ProcessListView: TListView;
    Panel1: TPanel;
    btnRefresh: TButton;
    btnKillProcess: TButton;
    BlockListBox: TListBox;
    Panel2: TPanel;
    btnAddToBlock: TButton;
    btnRemoveFromBlock: TButton;
    btnSaveBlockList: TButton;
    edtProcessName: TEdit;
    Label1: TLabel;
    GroupBox1: TGroupBox;
    chkAutoStart: TCheckBox;
    btnApplySettings: TButton;
    StatusBar1: TStatusBar;
    PopupMenu1: TPopupMenu;
    Refresh1: TMenuItem;
    KillProcess1: TMenuItem;
    N1: TMenuItem;
    Addtoblocklist1: TMenuItem;
    ImageList1: TImageList;
    ToolBar1: TToolBar;
    ToolButton1: TToolButton;
    ToolButton2: TToolButton;
    ToolButton3: TToolButton;
    ToolButton4: TToolButton;
    Button1: TButton;
    Button2: TButton;
    Memo1: TMemo;
    procedure FormCreate(Sender: TObject);
    procedure btnRefreshClick(Sender: TObject);
    procedure btnKillProcessClick(Sender: TObject);
    procedure btnAddToBlockClick(Sender: TObject);
    procedure btnRemoveFromBlockClick(Sender: TObject);
    procedure btnSaveBlockListClick(Sender: TObject);
    procedure btnApplySettingsClick(Sender: TObject);
    procedure ProcessListViewDblClick(Sender: TObject);
    procedure ProcessListViewColumnClick(Sender: TObject; Column: TListColumn);
    procedure ProcessListViewCompare(Sender: TObject; Item1, Item2: TListItem;
      Data: Integer; var Compare: Integer);
    procedure FormDestroy(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure ToolButton4Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure Button2Click(Sender: TObject);
  private
    { Private declarations }
    FSortColumn: Integer;
    FSortAscending: Boolean;
    procedure LoadProcessList;
    procedure LoadBlockList;
    procedure SaveBlockList;
    procedure UpdateProcessMonitoring;
    procedure SetAutoStart(Enabled: Boolean);
    function IsAutoStartEnabled: Boolean;
    function GetProcessUserName(PID: Cardinal): string;
    function IsProcessRunning(const ProcessName: string): Boolean;
  public
    { Public declarations }
  end;

var
  ProcessManagerForm: TProcessManagerForm;

implementation


{$R *.dfm}

uses
  TLHelp32, PsAPI, ShellAPI,ProcessMonitor,uCpuAndRAM_Usage;

var GProcessMonitor:TProcessMonitor;

{ TProcessManagerForm }

procedure TProcessManagerForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
inherited FormClose(Sender,Action); //继承父窗体的同名事件，必须有这一句
TProcessMonitor2.Stop;
end;

procedure TProcessManagerForm.FormCreate(Sender: TObject);
begin
  inherited FormCreate(Sender); //继承父窗体的同名事件，必须有这一句

  FSortColumn := 0;
  FSortAscending := True;

  GProcessMonitor:=TProcessMonitor.Create;

  if assigned(GProcessMonitor) then
  begin
    if GProcessMonitor.Suspended then
     GProcessMonitor.Resume;
  end;


  // 设置列表视图
  ProcessListView.ViewStyle := vsReport;
  ProcessListView.RowSelect := True;
  ProcessListView.GridLines := True;
  ProcessListView.FullDrag := True;
  
  // 添加列
  with ProcessListView.Columns.Add do
  begin
    Caption := '进程名';
    Width := 150;
  end;
  with ProcessListView.Columns.Add do
  begin
    Caption := 'PID';
    Width := 80;
  end;
  with ProcessListView.Columns.Add do
  begin
    Caption := '用户名';
    Width := 120;
  end;
  with ProcessListView.Columns.Add do
  begin
    Caption := '内存使用';
    Width := 100;
  end;
  
  // 加载数据
  LoadProcessList;
  LoadBlockList;
  chkAutoStart.Checked := IsAutoStartEnabled;
  
  StatusBar1.Panels[0].Text := '就绪';
end;

procedure TProcessManagerForm.FormDestroy(Sender: TObject);
begin
TProcessMonitor2.Stop;
GProcessMonitor.Terminate;
GProcessMonitor.WaitFor;
GProcessMonitor.Free;

end;

procedure TProcessManagerForm.LoadProcessList;
var
  SnapShot: THandle;
  ProcessEntry: TProcessEntry32;
  ListItem: TListItem;
  ProcessHandle: THandle;
  MemoryCounters: TProcessMemoryCounters;
  UserName: string;
begin
  ProcessListView.Items.BeginUpdate;
  try
    ProcessListView.Items.Clear;
    
    SnapShot := CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
    if SnapShot <> INVALID_HANDLE_VALUE then
    begin
      try
        ProcessEntry.dwSize := SizeOf(ProcessEntry);
        if Process32First(SnapShot, ProcessEntry) then
        begin
          repeat
            ListItem := ProcessListView.Items.Add;
            ListItem.Caption := ProcessEntry.szExeFile;
            ListItem.SubItems.Add(IntToStr(ProcessEntry.th32ProcessID));
            
            // 获取用户名
            UserName := GetProcessUserName(ProcessEntry.th32ProcessID);
            ListItem.SubItems.Add(UserName);
            
            // 获取内存使用
            ProcessHandle := OpenProcess(PROCESS_QUERY_INFORMATION or PROCESS_VM_READ,
                                       False, ProcessEntry.th32ProcessID);
            if ProcessHandle <> 0 then
            begin
              try
                MemoryCounters.cb := SizeOf(MemoryCounters);
                if GetProcessMemoryInfo(ProcessHandle, @MemoryCounters, SizeOf(MemoryCounters)) then
                begin
                  //取得进程的工作集内存（单位：字节）
                  ListItem.SubItems.Add(Format('%.2f MB', 
                    [MemoryCounters.WorkingSetSize / (1024 * 1024)]));
                end
                else
                begin
                  ListItem.SubItems.Add('N/A');
                end;
              finally
                CloseHandle(ProcessHandle);
              end;
            end
            else
            begin
              ListItem.SubItems.Add('N/A');
            end;
            
            // 存储PID用于排序
            ListItem.Data := Pointer(ProcessEntry.th32ProcessID);
            
          until not Process32Next(SnapShot, ProcessEntry);
        end;
      finally
        CloseHandle(SnapShot);
      end;
    end;
    
    StatusBar1.Panels[0].Text := Format('共 %d 个进程', [ProcessListView.Items.Count]);
    
  finally
    ProcessListView.Items.EndUpdate;
  end;
end;

function TProcessManagerForm.GetProcessUserName(PID: Cardinal): string;
var
  ProcessHandle: THandle;
  Token: THandle;
  UserSize: DWORD;
  UserInfo: PTokenUser;
  NameSize: DWORD;
  DomainSize: DWORD;
  NameUse: SID_NAME_USE;
  UserName, DomainName: string;
begin
  Result := 'SYSTEM';
  ProcessHandle := OpenProcess(PROCESS_QUERY_INFORMATION, False, PID);
  if ProcessHandle <> 0 then
  begin
    try
      if OpenProcessToken(ProcessHandle, TOKEN_QUERY, Token) then
      begin
        try
          GetTokenInformation(Token, TokenUser, nil, 0, UserSize);
          UserInfo := GetMemory(UserSize);
          try
            if GetTokenInformation(Token, TokenUser, UserInfo, UserSize, UserSize) then
            begin
              NameSize := 0;
              DomainSize := 0;
              LookupAccountSid(nil, UserInfo.User.Sid, nil, NameSize, nil, DomainSize, NameUse);
              if NameSize > 0 then
              begin
                SetLength(UserName, NameSize);
                SetLength(DomainName, DomainSize);
                if LookupAccountSid(nil, UserInfo.User.Sid, PChar(UserName), NameSize,
                   PChar(DomainName), DomainSize, NameUse) then
                begin
                  SetLength(UserName, StrLen(PChar(UserName)));
                  SetLength(DomainName, StrLen(PChar(DomainName)));
                  Result := DomainName + '\' + UserName;
                end;
              end;
            end;
          finally
            FreeMemory(UserInfo);
          end;
        finally
          CloseHandle(Token);
        end;
      end;
    finally
      CloseHandle(ProcessHandle);
    end;
  end;
end;

procedure TProcessManagerForm.btnRefreshClick(Sender: TObject);
begin
  LoadProcessList;
end;

procedure TProcessManagerForm.btnKillProcessClick(Sender: TObject);
var
  ProcessID: Cardinal;
  ProcessHandle: THandle;
begin
  if ProcessListView.Selected <> nil then
  begin
    ProcessID := Cardinal(ProcessListView.Selected.Data);
    
    if MessageDlg(Format('确定要终止进程 "%s" (PID: %d) 吗?', 
        [ProcessListView.Selected.Caption, ProcessID]), 
        mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      ProcessHandle := OpenProcess(PROCESS_TERMINATE, False, ProcessID);
      if ProcessHandle <> 0 then
      begin
        try
          if TerminateProcess(ProcessHandle, 0) then
          begin
            StatusBar1.Panels[0].Text := Format('进程 %s 已终止', [ProcessListView.Selected.Caption]);
            LoadProcessList;
          end
          else
          begin
            MessageDlg('无法终止进程。可能需要管理员权限。', mtError, [mbOK], 0);
          end;
        finally
          CloseHandle(ProcessHandle);
        end;
      end
      else
      begin
        MessageDlg('无法打开进程。可能需要管理员权限。', mtError, [mbOK], 0);
      end;
    end;
  end
  else
  begin
    MessageDlg('请选择一个进程。', mtInformation, [mbOK], 0);
  end;
end;

procedure TProcessManagerForm.btnAddToBlockClick(Sender: TObject);
var
  ProcessName: string;
begin
  ProcessName := Trim(edtProcessName.Text);
  if ProcessName = '' then
  begin
    if ProcessListView.Selected <> nil then
      ProcessName := ProcessListView.Selected.Caption
    else
    begin
      MessageDlg('请输入进程名或从列表中选择一个进程。', mtInformation, [mbOK], 0);
      Exit;
    end;
  end;
  
  // 确保有.exe扩展名
  if not SameText(ExtractFileExt(ProcessName), '.exe') then
    ProcessName := ProcessName + '.exe';
    
  if BlockListBox.Items.IndexOf(ProcessName) = -1 then
  begin
    BlockListBox.Items.Add(ProcessName);
    StatusBar1.Panels[0].Text := Format('已添加 %s 到阻止列表', [ProcessName]);
  end
  else
  begin
    MessageDlg('该进程已在阻止列表中。', mtInformation, [mbOK], 0);
  end;
end;

procedure TProcessManagerForm.btnRemoveFromBlockClick(Sender: TObject);
begin
  if BlockListBox.ItemIndex >= 0 then
  begin
    BlockListBox.Items.Delete(BlockListBox.ItemIndex);
  end
  else
  begin
    MessageDlg('请选择要移除的进程。', mtInformation, [mbOK], 0);
  end;
end;

procedure TProcessManagerForm.LoadBlockList;
var
  Reg: TRegistry;
  BlockList: TStringList;
  i: Integer;
begin
  BlockListBox.Items.Clear;
  
  Reg := TRegistry.Create;
  BlockList := TStringList.Create;
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly('\Software\ProcessManager') then
    begin
      if Reg.ValueExists('BlockList') then
      begin
        BlockList.CommaText := Reg.ReadString('BlockList');
        BlockListBox.Items.Assign(BlockList);
      end;
      Reg.CloseKey;
    end;
  finally
    BlockList.Free;
    Reg.Free;
  end;
  
  StatusBar1.Panels[0].Text := Format('阻止列表: %d 个进程', [BlockListBox.Items.Count]);
end;

procedure TProcessManagerForm.SaveBlockList;
var
  Reg: TRegistry;
  BlockList: TStringList;
begin
  Reg := TRegistry.Create;
  BlockList := TStringList.Create;
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKey('\Software\ProcessManager', True) then
    begin
      BlockList.Assign(BlockListBox.Items);
      Reg.WriteString('BlockList', BlockList.CommaText);
      Reg.CloseKey;
    end;
  finally
    BlockList.Free;
    Reg.Free;
  end;
  
  UpdateProcessMonitoring;
  StatusBar1.Panels[0].Text := '阻止列表已保存';
end;

procedure TProcessManagerForm.btnSaveBlockListClick(Sender: TObject);
begin
  SaveBlockList;
end;

procedure TProcessManagerForm.Button1Click(Sender: TObject);
var
CPUUsage: Integer;
TotalMemMB, UsedMemMB: Double;
begin
  // 获取 CPU 使用率
  CPUUsage := GetCPUUsage;
  showmessage( Format('CPU 使用率: %d%%', [CPUUsage]) );

 // 获取内存使用情况
  GetMemoryUsage(TotalMemMB, UsedMemMB);
  self.Caption := Format('内存使用: %.2f MB / %.2f MB', [UsedMemMB, TotalMemMB]);
end;

procedure TProcessManagerForm.Button2Click(Sender: TObject);
begin

//ShowMessage(formatdatetime('yyyy-M-d',now));exit;

{TProcessMonitor2.GetInstance(procedure(ProcInfo:TProcessInfo) begin
 Memo1.Lines.Add(ProcInfo.pid.ToString+' '+ProcInfo.procName);
end).Resume; }
TProcessMonitor2.Start(procedure(ProcInfo:TProcessInfo) begin
 Memo1.Lines.Add('['+DateTimeToStr(ProcInfo.HappenTime)+'] '+ProcInfo.pid.ToString
                 +' '+ProcInfo.procName+' '+ProcInfo.exePath);
end);

end;

procedure TProcessManagerForm.UpdateProcessMonitoring;
begin
  // 这里可以实现进程监控逻辑
  // 可以使用WMI、作业对象或其他Windows机制来阻止进程启动

  if assigned(GProcessMonitor) then
  begin
    if GProcessMonitor.Suspended then
     GProcessMonitor.Resume;
  end;

  StatusBar1.Panels[0].Text := '进程监控已更新';
end;

procedure TProcessManagerForm.SetAutoStart(Enabled: Boolean);
var
  Reg: TRegistry;
begin
  Reg := TRegistry.Create;
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKey('\Software\Microsoft\Windows\CurrentVersion\Run', False) then
    begin
      if Enabled then
      begin
        Reg.WriteString('ProcessManager', ParamStr(0));
      end
      else
      begin
        if Reg.ValueExists('ProcessManager') then
          Reg.DeleteValue('ProcessManager');
      end;
      Reg.CloseKey;
    end;
  finally
    Reg.Free;
  end;
end;

procedure TProcessManagerForm.ToolButton4Click(Sender: TObject);
begin
self.Close;
Application.Terminate;
end;

function TProcessManagerForm.IsAutoStartEnabled: Boolean;
var
  Reg: TRegistry;
begin
  Result := False;
  Reg := TRegistry.Create;
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly('\Software\Microsoft\Windows\CurrentVersion\Run') then
    begin
      Result := Reg.ValueExists('ProcessManager');
      Reg.CloseKey;
    end;
  finally
    Reg.Free;
  end;
end;

procedure TProcessManagerForm.btnApplySettingsClick(Sender: TObject);
begin
  SetAutoStart(chkAutoStart.Checked);
  SaveBlockList;
  
  if chkAutoStart.Checked then
    StatusBar1.Panels[0].Text := '设置已应用 - 程序将随系统启动'
  else
    StatusBar1.Panels[0].Text := '设置已应用';
end;

function TProcessManagerForm.IsProcessRunning(const ProcessName: string): Boolean;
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

procedure TProcessManagerForm.ProcessListViewDblClick(Sender: TObject);
begin
  if ProcessListView.Selected <> nil then
  begin
    edtProcessName.Text := ProcessListView.Selected.Caption;
  end;
end;

procedure TProcessManagerForm.ProcessListViewColumnClick(Sender: TObject;
  Column: TListColumn);
begin
  if FSortColumn = Column.Index then
    FSortAscending := not FSortAscending
  else
    FSortColumn := Column.Index;
    
  (Sender as TCustomListView).AlphaSort;
end;

procedure TProcessManagerForm.ProcessListViewCompare(Sender: TObject; Item1,
  Item2: TListItem; Data: Integer; var Compare: Integer);
var
  Value1, Value2: string;
  Int1, Int2: Integer;
  Float1, Float2: Double;
begin
  case FSortColumn of
    0: Compare := CompareText(Item1.Caption, Item2.Caption);
    1: begin
         Int1 := StrToIntDef(Item1.SubItems[0], 0);
         Int2 := StrToIntDef(Item2.SubItems[0], 0);
         Compare := Int1 - Int2;
       end;
    2: Compare := CompareText(Item1.SubItems[1], Item2.SubItems[1]);
    3: begin
         Value1 := StringReplace(Item1.SubItems[2], ' MB', '', [rfReplaceAll]);
         Value2 := StringReplace(Item2.SubItems[2], ' MB', '', [rfReplaceAll]);
         Float1 := StrToFloatDef(Value1, 0);
         Float2 := StrToFloatDef(Value2, 0);
         if Float1 < Float2 then Compare := -1
         else if Float1 > Float2 then Compare := 1
         else Compare := 0;
       end;
  else
    Compare := 0;
  end;
  
  if not FSortAscending then
    Compare := -Compare;
end;

end.