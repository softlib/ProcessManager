{项目主文件}
{使用Delphi 11.2开发的进程管理工具，可以阻止指定进程在系统启动时运行。}
program ProcessManager;
uses
  Vcl.Forms,
  MainForm in 'MainForm.pas' {ProcessManagerForm},
  ProcessMonitor in 'ProcessMonitor.pas',
  uCpuAndRAM_Usage in 'uCpuAndRAM_Usage.pas',
  ProcessMonitor2 in 'ProcessMonitor2.pas',
  BaseBoardInfo in 'BaseBoardInfo.pas';

{$R *.res}

begin
  System.ReportMemoryLeaksOnShutdown:=true;
  Application.Initialize;
  Application.MainFormOnTaskbar := false;
  Application.Title := 'Windows 进程管理器';
  Application.CreateForm(TProcessManagerForm, ProcessManagerForm);
  Application.Run;
end.