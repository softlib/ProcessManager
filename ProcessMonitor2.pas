{进程监控服务单元}
unit ProcessMonitor2;
interface

uses
  System.Classes, System.SysUtils, Winapi.Windows
  , System.Win.Registry,winapi.TlHelp32,Winapi.ActiveX
  ,WbemScripting_TLB
  ;

type
  TProcessInfo=record
    pid: Cardinal;
    procName:string;
    cmdLine:string;
    exePath:string;
    HappenTime:TDateTime;
    constructor Create(pid:Cardinal;Name:string;HappenTime:TDateTime;exePath:string);
  end;
  TProcessMonitor2 = class(TThread)
   private
     class  var FInstance:TProcessMonitor2;
     class  var FAppClosed:Boolean;
     class constructor Create;
     class destructor Destroy;
  private
     Locator        : SWbemLocator;
     Service        : SWbemServices;
     wmiDateTime    : SWbemDateTime;
     wmiProcesses   : ISWbemEventSource;
     FCallback:TProc<TProcessInfo>;
     constructor Create(ACallBack:TProc<TProcessInfo>);
     destructor Destroy; override;
  protected
    procedure Execute; override;
  public
    class function GetInstance(ACallBack:TProc<TProcessInfo>):TProcessMonitor2;


    class procedure Start(ACallBack:TProc<TProcessInfo>);
    class procedure Stop();

  end;

implementation
uses vcl.Forms,dateUtils,variants;

function VarArrayToStr(const vArray: variant): string;

    function _VarToStr(const V: variant): string;
    var
    Vt: integer;
    begin
    Vt := VarType(V);
        case Vt of
          varSmallint,
          varInteger  : Result := IntToStr(integer(V));
          varSingle,
          varDouble,
          varCurrency : Result := FloatToStr(Double(V));
          varDate     : Result := VarToStr(V);
          varOleStr   : Result := WideString(V);
          varBoolean  : Result := VarToStr(V);
          varVariant  : Result := VarToStr(Variant(V));
          varByte     : Result := char(byte(V));
          varString   : Result := String(V);
          varArray    : Result := VarArrayToStr(Variant(V));
        end;
    end;

var
i : integer;
begin
    Result := '[';
     if (VarType(vArray) and VarArray)=0 then
       Result := _VarToStr(vArray)
    else
    for i := VarArrayLowBound(vArray, 1) to VarArrayHighBound(vArray, 1) do
     if i=VarArrayLowBound(vArray, 1)  then
      Result := Result+_VarToStr(vArray[i])
     else
      Result := Result+'|'+_VarToStr(vArray[i]);

    Result:=Result+']';
end;

function VarStrNull(const V:OleVariant):string; //avoid problems with null strings
begin
  Result:='';
  if not VarIsNull(V) then
  begin
    if VarIsArray(V) then
       Result:=VarArrayToStr(V)
    else
    Result:=VarToStr(V);
  end;
end;

{ TProcessMonitor2 }

constructor TProcessMonitor2.Create(ACallBack:TProc<TProcessInfo>);
var
   strSever       : WideString;
   strNameSpace   : WideString;
   strUser        : WideString;
   strPassword    : WideString;
   strLocale      : WideString;
   strAuthority   : WideString;
   iSecurityFlags : Integer;
begin
  inherited Create(True);
  FCallback:=ACallBack;
  strSever       := '.';
  strNameSpace   := 'root\CIMV2';
  strUser        := '';
  strPassword    := '';
  strLocale      := '';
  strAuthority   := '';
  iSecurityFlags := 0;


  Locator := CoSWbemLocator.Create;
  Service := Locator.ConnectServer(strSever,strNameSpace,strUser,strPassword,
                                       strLocale,strAuthority,iSecurityFlags,nil);
  wmiDateTime := CoSWbemDateTime.Create;

end;



destructor TProcessMonitor2.Destroy;
begin
  Locator        := nil;
  Service        := nil;
  wmiDateTime    := nil;
  wmiProcesses   := nil;
  inherited;
end;


procedure TProcessMonitor2.Execute;
var
  I: Integer;
  Proc           : OleVariant;
  strText        : String;
  CurPID:cardinal;
  ReportedLength: Integer;
  wmiClass       : WideString;
  strQuery       : WideString;
  iFlags         : Integer;
begin
 (* CoInitialize(nil);
  try
  TThread.Queue(nil,procedure begin
     wmiClass := QuotedStr('Win32_Process'); //Win32_DiskDrive Win32_PnPEntity  Win32_Process
     strQuery := 'SELECT * FROM __InstanceOperationEvent WITHIN 1 '+
                   'WHERE TargetInstance ISA '+wmiClass;
     iFlags       := wbemFlagForwardOnly or wbemFlagReturnImmediately;
     try
     wmiProcesses := Service.ExecNotificationQuery(strQuery,'WQL',iFlags,nil);

     except  on E:exception do
            MessageBox(0,PChar(E.Message),'wmiProcesses',0);
     end;
   end);
 //  MessageBox(0,PChar(strText),'created林',0);

  while not Terminated do
  begin
   // if Terminated then break;
    TThread.ForceQueue(nil,procedure begin
      try
       //监视开始
        Proc := wmiProcesses.NextEvent(30);
       { MessageBox(0,PChar(strText),'监控中...',0);

        }
        if Proc.Path_.class='__InstanceCreationEvent' then
        begin
         //  if Terminated then break;

           strText := Proc.TargetInstance.Caption;
           CurPID:=Proc.TargetInstance.Handle;


           if Assigned(FCallback) then
           begin
            TThread.Queue(nil,procedure begin
               FCallback(TProcessInfo.Create(CurPID,strText));
            end);

           end;

        end
        else
        if Proc.Path_.class='__InstanceDeletionEvent' then
        begin
          //  if Terminated then break;
            strText := Proc.TargetInstance.Caption;
            CurPID:=Proc.TargetInstance.Handle;

            TThread.Queue(nil,procedure begin
               FCallback(TProcessInfo.Create(CurPID,strText));
            end);

        end;

      except  on E:exception do
        //  MessageBox(0,PChar(E.Message),'监控中...',0);
        // if Terminated then break;
      end;
      end);
  end; //while end
  finally
    CoUninitialize;
  end;  *)
end;

class function TProcessMonitor2.GetInstance(ACallBack:TProc<TProcessInfo>): TProcessMonitor2;
begin
  if Not Assigned(FInstance) then
  begin
    FInstance:=TProcessMonitor2.Create(ACallBack);
  end;

  result:=FInstance;
end;


class constructor TProcessMonitor2.Create;
begin
  FInstance:=nil;
end;
class destructor TProcessMonitor2.Destroy;
begin
  if assigned(FInstance) then
    freeandnil(FInstance);
end;




{$region'非线程版本'}

class procedure TProcessMonitor2.Start(ACallBack:TProc<TProcessInfo>);
var
   Locator        : SWbemLocator;
   Service        : SWbemServices;
   wmiDateTime    : SWbemDateTime;
   wmiProcesses   : ISWbemEventSource;

   strSever       : WideString;
   strNameSpace   : WideString;
   strUser        : WideString;
   strPassword    : WideString;
   strLocale      : WideString;
   strAuthority   : WideString;
   iSecurityFlags : Integer;
  I: Integer;
  Proc           : OleVariant;
  strText        : String;
  CurPID:cardinal;
  ReportedLength: Integer;
  wmiClass       : WideString;
  strQuery       : WideString;
  iFlags         : Integer;
begin

  strSever       := '.';
  strNameSpace   := 'root\CIMV2';
  strUser        := '';
  strPassword    := '';
  strLocale      := '';
  strAuthority   := '';
  iSecurityFlags := 0;


  Locator := CoSWbemLocator.Create;
  Service := Locator.ConnectServer(strSever,strNameSpace,strUser,strPassword,
                                       strLocale,strAuthority,iSecurityFlags,nil);
  wmiDateTime := CoSWbemDateTime.Create;

  wmiClass := QuotedStr('Win32_Process'); //Win32_DiskDrive Win32_PnPEntity  Win32_Process
  strQuery := 'SELECT * FROM __InstanceOperationEvent WITHIN 1 '+
                   'WHERE TargetInstance ISA '+wmiClass;
  iFlags       := wbemFlagForwardOnly or wbemFlagReturnImmediately;


     wmiProcesses := Service.ExecNotificationQuery(strQuery,'WQL',iFlags,nil);
     FAppClosed:=false;
     while True do
     try
       //监视开始
        Application.ProcessMessages;

        if FAppClosed then break;
        

        Proc := wmiProcesses.NextEvent(10);
        if Proc.Path_.class='__InstanceCreationEvent' then
        begin
           if FAppClosed then break;
          // strText := VarStrNull（Proc.TargetInstance.Caption）; //OK
           strText := VarStrNull(Proc.TargetInstance.Name);  //OK
           CurPID:=Proc.TargetInstance.Handle;

           var cmdLine:=VarStrNull(Proc.TargetInstance.CommandLine);
           var exePath:=VarStrNull(Proc.TargetInstance.ExecutablePath);

           var procId:=Proc.TargetInstance.ProcessId;

           var procDesc:=VarStrNull(Proc.TargetInstance.Description);

           var ProcOSName:=VarStrNull(Proc.TargetInstance.OSName);

           wmiDateTime.Value := Proc.TargetInstance.CreationDate;

           if FAppClosed then break;
           if Assigned(ACallBack) then
           begin

            ACallBack(TProcessInfo.Create(CurPID,strText,wmiDateTime.GetVarDate(True),exePath ));
           end;

        end
        else
        if Proc.Path_.class='__InstanceDeletionEvent' then
        begin
           var exePath:=VarStrNull(Proc.TargetInstance.ExecutablePath);
            strText := Proc.TargetInstance.Caption;
            CurPID:=Proc.TargetInstance.Handle;
           { try
            wmiDateTime.Value := Proc.TargetInstance.TerminationDate;//终止时间
            Except on E:Exception do
               MessageBox(0,PChar(' exit '+E.Message),'终止时间',0);
            end;
            MessageBox(0,PChar(strText+' exit '+exePath),'退出...',0);
          }

          // MessageBox(0,PChar('hello exit 2'),'退出...',0);

           if Assigned(ACallBack) then
             ACallBack(TProcessInfo.Create(CurPID,strText,wmiDateTime.GetVarDate(True),exePath));

           if FAppClosed then break;
        end;
        Application.ProcessMessages;
      except  on E:exception do
         // MessageBox(0,PChar(E.Message),'监控异常',0);
      end;
end;

class procedure TProcessMonitor2.Stop;
begin
 FAppClosed:=true;
 Application.ProcessMessages;
end;
{$endregion'非线程版本'}

{ TProcessInfo }

constructor TProcessInfo.Create(pid:Cardinal;Name:string;HappenTime:TDateTime;exePath:string);
begin
pid:=pid;
procName:=Name;
self.HappenTime:=HappenTime;
self.exePath:=exePath;
end;

end.
