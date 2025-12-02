object ProcessManagerForm: TProcessManagerForm
  Left = 0
  Top = 0
  Caption = 'Windows '#36827#31243#31649#29702#22120
  ClientHeight = 600
  ClientWidth = 900
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 13
  object PageControl1: TPageControl
    Left = 0
    Top = 29
    Width = 900
    Height = 552
    ActivePage = TabSheet2
    Align = alClient
    TabOrder = 0
    ExplicitWidth = 896
    ExplicitHeight = 551
    object TabSheet1: TTabSheet
      Caption = #36827#31243#21015#34920
      object ProcessListView: TListView
        Left = 0
        Top = 41
        Width = 892
        Height = 483
        Align = alClient
        Columns = <>
        PopupMenu = PopupMenu1
        TabOrder = 0
        ViewStyle = vsReport
        OnColumnClick = ProcessListViewColumnClick
        OnCompare = ProcessListViewCompare
        OnDblClick = ProcessListViewDblClick
      end
      object Panel1: TPanel
        Left = 0
        Top = 0
        Width = 892
        Height = 41
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 1
        object btnRefresh: TButton
          Left = 8
          Top = 8
          Width = 75
          Height = 25
          Caption = #21047#26032
          TabOrder = 0
          OnClick = btnRefreshClick
        end
        object btnKillProcess: TButton
          Left = 89
          Top = 8
          Width = 75
          Height = 25
          Caption = #32456#27490#36827#31243
          TabOrder = 1
          OnClick = btnKillProcessClick
        end
        object Button1: TButton
          Left = 512
          Top = 10
          Width = 75
          Height = 25
          Caption = 'Test'
          TabOrder = 2
          OnClick = Button1Click
        end
      end
    end
    object TabSheet2: TTabSheet
      Caption = #38459#27490#21015#34920
      ImageIndex = 1
      object BlockListBox: TListBox
        Left = 0
        Top = 89
        Width = 892
        Height = 435
        Align = alClient
        ItemHeight = 13
        TabOrder = 0
        ExplicitWidth = 888
        ExplicitHeight = 434
      end
      object Panel2: TPanel
        Left = 0
        Top = 0
        Width = 892
        Height = 89
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 1
        ExplicitWidth = 888
        object Label1: TLabel
          Left = 16
          Top = 16
          Width = 40
          Height = 13
          Caption = #36827#31243#21517':'
        end
        object edtProcessName: TEdit
          Left = 70
          Top = 13
          Width = 179
          Height = 21
          TabOrder = 0
          Text = 'notepad.exe'
        end
        object btnAddToBlock: TButton
          Left = 255
          Top = 11
          Width = 90
          Height = 25
          Caption = #28155#21152#21040#38459#27490#21015#34920
          TabOrder = 1
          OnClick = btnAddToBlockClick
        end
        object btnRemoveFromBlock: TButton
          Left = 351
          Top = 11
          Width = 90
          Height = 25
          Caption = #20174#21015#34920#31227#38500
          TabOrder = 2
          OnClick = btnRemoveFromBlockClick
        end
        object btnSaveBlockList: TButton
          Left = 447
          Top = 11
          Width = 90
          Height = 25
          Caption = #20445#23384#21015#34920
          TabOrder = 3
          OnClick = btnSaveBlockListClick
        end
        object GroupBox1: TGroupBox
          Left = 16
          Top = 40
          Width = 521
          Height = 41
          Caption = #21551#21160#35774#32622
          TabOrder = 4
          object chkAutoStart: TCheckBox
            Left = 16
            Top = 16
            Width = 257
            Height = 17
            Caption = #38543'Windows'#33258#21160#21551#21160#36827#31243#31649#29702#22120
            TabOrder = 0
          end
          object btnApplySettings: TButton
            Left = 279
            Top = 12
            Width = 75
            Height = 25
            Caption = #24212#29992#35774#32622
            TabOrder = 1
            OnClick = btnApplySettingsClick
          end
        end
        object Button2: TButton
          Left = 543
          Top = 0
          Width = 146
          Height = 25
          Caption = #30417#21548#36827#31243#21551#21160#21644#36864#20986
          TabOrder = 5
          OnClick = Button2Click
        end
        object Memo1: TMemo
          Left = 543
          Top = 25
          Width = 338
          Height = 58
          Lines.Strings = (
            'Memo1')
          ScrollBars = ssBoth
          TabOrder = 6
        end
      end
    end
  end
  object ToolBar1: TToolBar
    Left = 0
    Top = 0
    Width = 900
    Height = 29
    ButtonHeight = 21
    ButtonWidth = 31
    ShowCaptions = True
    TabOrder = 1
    ExplicitWidth = 896
    object ToolButton1: TToolButton
      Left = 0
      Top = 0
      Caption = #21047#26032
      ImageIndex = 0
      OnClick = btnRefreshClick
    end
    object ToolButton2: TToolButton
      Left = 31
      Top = 0
      Caption = #32456#27490
      ImageIndex = 1
      OnClick = btnKillProcessClick
    end
    object ToolButton3: TToolButton
      Left = 62
      Top = 0
      Width = 8
      Caption = 'ToolButton3'
      ImageIndex = 2
      Style = tbsSeparator
    end
    object ToolButton4: TToolButton
      Left = 70
      Top = 0
      Caption = #36864#20986
      ImageIndex = 2
      OnClick = ToolButton4Click
    end
  end
  object StatusBar1: TStatusBar
    Left = 0
    Top = 581
    Width = 900
    Height = 19
    Panels = <
      item
        Width = 500
      end>
    ExplicitTop = 580
    ExplicitWidth = 896
  end
  object PopupMenu1: TPopupMenu
    Left = 432
    Top = 200
    object Refresh1: TMenuItem
      Caption = #21047#26032
      OnClick = btnRefreshClick
    end
    object KillProcess1: TMenuItem
      Caption = #32456#27490#36827#31243
      OnClick = btnKillProcessClick
    end
    object N1: TMenuItem
      Caption = '-'
    end
    object Addtoblocklist1: TMenuItem
      Caption = #28155#21152#21040#38459#27490#21015#34920
      OnClick = btnAddToBlockClick
    end
  end
  object ImageList1: TImageList
    Left = 456
    Top = 856
  end
end
