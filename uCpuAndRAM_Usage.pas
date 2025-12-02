unit uCpuAndRAM_Usage;
{
 WMI 查询的性能：频繁执行 WMI 查询可能会对系统性能有轻微影响，请根据实际需要设置合理的查询间隔。
}


interface
uses
  Winapi.Windows,System.SysUtils,classes, Winapi.ActiveX, System.Win.ComObj, Vcl.Forms,System.Variants; // 需要的单元


function GetCPUUsage: Integer;
procedure GetMemoryUsage(var TotalPhysicalMB, UsedPhysicalMB: Double);

implementation

var
  FSWbemLocator: OLEVariant;
  FWMIService: OLEVariant;

{查询 CPU 使用率
 CPU 使用率可以通过 Win32_Processor 类中的 LoadPercentage 属性获取。
 这个属性代表了处理器在快照时间点的负载百分比
}


function GetCPUUsage: Integer;
var
  WMIQuery: OLEVariant;
  WMIEnum: IEnumVariant;
  WMIObj: OLEVariant;
  Temp: LongWord;
begin
  Result := 0;
  // 执行 WMI 查询
  WMIQuery := FWMIService.ExecQuery('SELECT LoadPercentage FROM Win32_Processor', 'WQL', 0, null);
  WMIEnum := IEnumVariant(IUnknown(WMIQuery._NewEnum));

  // 遍历查询结果（通常有多个 CPU 或核心时）
  if WMIEnum.Next(1, WMIObj, Temp) = S_OK then
  begin
    // 获取 LoadPercentage 属性
    Result := WMIObj.Properties_.Item('LoadPercentage', 0).Value;
    WMIObj := Unassigned;
  end;
end;

{查询内存使用情况
 系统的内存使用信息可以通过 Win32_OperatingSystem 类获取
}
procedure GetMemoryUsage(var TotalPhysicalMB, UsedPhysicalMB: Double);
var
  WMIQuery: OLEVariant;
  WMIEnum: IEnumVariant;
  WMIObj: OLEVariant;
  Temp: LongWord;
  TotalVisibleMemory, FreePhysicalMemory: UInt64;
begin
  // 执行 WMI 查询
  WMIQuery := FWMIService.ExecQuery('SELECT TotalVisibleMemorySize, FreePhysicalMemory FROM Win32_OperatingSystem', 'WQL', 0, null);
  WMIEnum := IEnumVariant(IUnknown(WMIQuery._NewEnum));

  if WMIEnum.Next(1, WMIObj, Temp) = S_OK then
  begin
    // 获取总物理内存和空闲物理内存，单位是 KB
    TotalVisibleMemory := WMIObj.Properties_.Item('TotalVisibleMemorySize', 0).Value;
    FreePhysicalMemory := WMIObj.Properties_.Item('FreePhysicalMemory', 0).Value;
    WMIObj := Unassigned;

    // 转换为 MB 并计算已使用内存
    TotalPhysicalMB := TotalVisibleMemory / 1024.0;
    UsedPhysicalMB := (TotalVisibleMemory - FreePhysicalMemory) / 1024.0;
  end;
end;



initialization
 // 初始化 COM
  CoInitialize(nil);
  // 创建 WMI 定位器和服务连接
  FSWbemLocator := CreateOleObject('WbemScripting.SWbemLocator');
  FWMIService := FSWbemLocator.ConnectServer('localhost', 'root\CIMV2', '', '');

finalization
// 释放资源并反初始化 COM
  FWMIService := Unassigned;
  FSWbemLocator := Unassigned;
  CoUninitialize;
end.
