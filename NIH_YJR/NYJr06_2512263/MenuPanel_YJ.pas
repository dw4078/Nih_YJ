unit MenuPanel_YJ;

interface

uses
  dtmdl, System.Classes, Vcl.Controls, Vcl.ExtCtrls, Vcl.Graphics,
  System.SysUtils,
  Windows, Vcl.StdCtrls, Vcl.Menus, Winapi.Messages;

type
  TMenuPn = class(TCustomPanel)
  private

    FOnImage: TImage;
    FOffImage: TImage;
    FArrUImage: TImage;
    FArrDImage: TImage;
    FMenuLabel: TLabel;
    FOpened: Boolean;
    FBldSeq: string;
    FSensorCode:string;
    FSensorSeq:string;
    FTag_Id:string;

    FMenuLevel : integer;
    FSubMenuCnt : integer;
    FPopupMenu: TPopupMenu;

    FText: string;            // 패널에 표시할 텍스트
    FTextColor: TColor;       // 텍스트 색상

// for YJ
    FEquipNo: string;
// for YJ

    FOnArrowClick: TNotifyEvent;

    procedure SetLabelCaption(const Value: string);
    function  GetLabelCaption: string;
    procedure PanelClick(Sender: TObject); // 패널 클릭 이벤트 핸들러
    procedure ArrowClick(Sender: TObject);
    procedure SetPopupMenu(Value: TPopupMenu);

    procedure SetText(const Value: string);
    procedure SetTextColor(const Value: TColor);

  protected
    procedure Paint; override; // 패널을 그리는 메서드 오버라이드
    procedure WndProc(var Message: TMessage); override;
//    procedure Click; override; // 클릭 이벤트 오버라이드
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetSubMenuCnt(const Count: integer);
    procedure SetMenuLevel(const Level: integer);
    procedure SetOnImage(const ResName: string);  // 파일 로드용 메서드
    procedure SetOffImage(const ResourceName: string);  // 파일 로드용 메서드

  published
    // 속성 공개 (런타임에서 사용 가능)
    property LabelCaption: string read GetLabelCaption write SetLabelCaption;
    // 소속된 SubMenu의 수
    property SubMenuCnt: integer read FSubMenuCnt write SetSubMenuCnt;
    property MenuLevel: integer read FMenuLevel write SetMenuLevel;
    // 이미지 파일을 설정할 수 있는 속성 추가
    property OnImageFile: string write SetOnImage;
    property OffImageFile: string write SetOffImage;
    property Opened: boolean read FOpened write FOpened;

    property Text: string read FText write SetText;
    property TextColor: TColor read FTextColor write SetTextColor default clBlack;
    property Align;
    property Color;
    property OnClick;
    // 화살표 클릭시 동작 이벤트 프로퍼티
    property OnArrowClick: TNotifyEvent read FOnArrowClick write FOnArrowClick;
    property BldSeq: string read FBldSeq write FBldSeq;
    property SensorCode: string read FSensorCode write FSensorCode;
    property SensorSeq: string read FSensorSeq write FSensorSeq;
    property Tag_Id: string read FTag_Id write FTag_Id;
    property PopupMenu: TPopupMenu read FPopupMenu write SetPopupMenu;

// for YJ
    property EquipNo: string read FEquipNo write FEquipNo;

// for YJ
  end;

implementation

{ TMyCustomPanel }


constructor TMenuPn.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  // 기본 설정

  self.Width := 214; //227;
  self.Height := 36;
  self.BevelOuter := bvNone;
  self.ParentBackground := False;
  self.Color := clCream; // $00FFBF0;
//  Self.OnClick := PanelClick; // 패널 클릭 이벤트 연결

  FMenuLevel := 1;
  FSubMenuCnt := 0;

  FOnImage := TImage.Create(Self);
  FOnImage.Parent := Self;
  FOnImage.Stretch := True;
  FOnImage.Visible := False;
  FOnImage.OnClick := PanelClick;              // Label 클릭 이벤트 지정

  // OffImage 생성 및 설정
  FOffImage := TImage.Create(Self);
  FOffImage.Parent := Self;
  FOffImage.Width := 32;
  FOffImage.Height := 32;
//  FOffImage.Stretch := True;
  FOffImage.Visible := True;
  FOffImage.OnClick := PanelClick;              // Label 클릭 이벤트 지정

  // Label 설정
  FMenuLabel := TLabel.Create(Self);
  FMenuLabel.Parent := Self;
  FMenuLabel.Font.Name := #45208#45588#49828#53272#50612' Bold';
//  FMenuLabel.Font.Name := '나눔스퀘어 네오 OTF ExtraBold';
  FMenuLabel.Font.Style := [fsBold];
  FMenuLabel.Caption := Self.Caption;
  FMenuLabel.Font.Color := clBlack; // $00767165;  // Font 색상 변경
  FMenuLabel.Caption := Self.Caption;
  FMenuLabel.Alignment := taLeftJustify;         // LeftJustify로 정렬
  FMenuLabel.AutoSize := False;

  FMenuLabel.OnClick := PanelClick;              // Label 클릭 이벤트 지정

  FArrUImage := TImage.Create(Self);
  FArrUImage.Parent := Self;
  FArrUImage.Width := 16;
  FArrUImage.Height:= 16;
  FArrUImage.Left  := 190;
  FArrUImage.Top   := 9;
//  FArrUImage.Picture.LoadFromFile('.\Image\ArrowU.png');  // D:\Lyh_Swins\Work\D10.2\TKF\Exe\
  LoadPngFromResource(FArrUImage.Picture, 'ARROWU_PNG');

  FArrUImage.Visible := False;
  FArrUImage.OnClick := ArrowClick;

  FArrDImage := TImage.Create(Self);
  FArrDImage.Parent := Self;
  FArrDImage.Width := 16;
  FArrDImage.Height:= 16;
  FArrDImage.Left  := 190;
  FArrDImage.Top   := 9;
//  FArrDImage.Picture.LoadFromFile('.\Image\ArrowD.png'); // D:\Lyh_Swins\Work\D10.2\TKF\Exe\
  LoadPngFromResource(FArrDImage.Picture, 'ARROWD_PNG');
  FArrDImage.Visible := False;
  FArrDImage.OnClick := ArrowClick;

  SetMenuLevel(FMenuLevel);

//  self.BevelOuter := bvRaised;
//  FText := 'Menu Item';
  FTextColor := clBlack;
end;

destructor TMenuPn.Destroy;
begin
  inherited Destroy;
end;

procedure TMenuPn.SetText(const Value: string);
begin
  if FText <> Value then
  begin
    FText := Value;
    Invalidate; // 텍스트 변경 시 다시 그리기
  end;
end;

procedure TMenuPn.SetTextColor(const Value: TColor);
begin
  if FTextColor <> Value then
  begin
    FTextColor := Value;
    Invalidate; // 색상 변경 시 다시 그리기
  end;
end;

procedure TMenuPn.Paint;
var
  TextRect: TRect;
begin
  inherited;
  // 캔버스에 텍스트 그리기
  Canvas.Font.Color := FTextColor;
  Canvas.Brush.Style := bsClear; // 배경 투명
  TextRect := ClientRect;
  DrawText(Canvas.Handle, PChar(FText), -1, TextRect, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
end;

procedure TMenuPn.SetLabelCaption(const Value: string);
begin
  FMenuLabel.Caption := Value;
end;

function TMenuPn.GetLabelCaption: string;
begin
  Result := FMenuLabel.Caption;
end;

procedure TMenuPn.PanelClick(Sender: TObject);
begin
//  if not FIsOn then SetIsOn(True);

  if Assigned(OnClick) then OnClick(Self); // OnClick 이벤트 호출
end;
{
procedure TMenuPn.Click;
begin
  inherited;
  // 클릭 시 색상 변경 (예제 기능)
//  Color := Random($FFFFFF);
//  Invalidate; // 다시 그리기
end;
}

procedure TMenuPn.SetSubMenuCnt(const Count: integer);
begin
  FSubMenuCnt := Count;

  if (FMenuLevel = 2) or (FSubMenuCnt = 0) then
  begin
    FArrUImage.Visible := false;
    FArrDImage.Visible := false;
  end;
end;

procedure TMenuPn.SetMenuLevel(const Level: integer);
begin
  FMenuLevel := Level;

  if Level = 1 then
  begin
    Self.Height := 36;

    FOnImage.Width := 32;
    FOnImage.Height:= 32;
    FOnImage.Left  := 1;
    FOnImage.Top   := 1;
    FOffImage.Left := 1;
    FOffImage.Top  := 1;

    FArrUImage.Visible := True;
    FArrDImage.Visible := False;

    FMenuLabel.Font.Size := 14;
    FMenuLabel.SetBounds(38, 8, 170, 19);  // 초기 위치 및 크기 설정
  end
  // Child Menu
  else begin
    Self.Height := 30;

    FOnImage.Width := 24;
    FOnImage.Height:= 24;
    FOnImage.Left  := 28;
    FOnImage.Top   :=  3;
    FOffImage.Left := 28;
    FOffImage.Top  :=  3;

//    FOnImage.Picture.LoadFromFile('.\Image\Sensor24.png');  // D:\Lyh_Swins\Work\D10.2\TKF\Exe\
//    FOffImage.Picture.LoadFromFile('.\Image\Sensor24.png');  // D:\Lyh_Swins\Work\D10.2\TKF\Exe\
    LoadPngFromResource(FOnImage.Picture, 'SENSOR24_PNG');
    LoadPngFromResource(FOffImage.Picture, 'SENSOR24_PNG');

    FArrUImage.Visible := False;
    FArrDImage.Visible := False;

    FMenuLabel.Font.Size := 13;
    FMenuLabel.SetBounds(60, 5, 165, 18);  // 초기 위치 및 크기 설정

  end;
end;


procedure TMenuPn.SetOnImage(const ResName: string);
begin
//  if FileExists(FileName) then
//    FOnImage.Picture.LoadFromFile(FileName);
  LoadPngFromResource(FOnImage.Picture, ResName);
end;

procedure TMenuPn.SetOffImage(const ResourceName: string);
begin
//  if FileExists(FileName) then
//    FOffImage.Picture.LoadFromFile(FileName);
  LoadPngFromResource(FOffImage.Picture, ResourceName);
end;

procedure TMenuPn.ArrowClick(Sender: TObject);
begin
FOpened := not FOpened;  // 열림/닫힘 상태 토글

  if Sender = FArrUImage then
  begin
    FArrDImage.Visible := True;
    FArrUImage.Visible := False;
  end
  else if Sender = FArrDImage then
  begin
    FArrDImage.Visible := False;
    FArrUImage.Visible := True;
  end;

  if Assigned(FOnArrowClick) then
    FOnArrowClick(Self); // 외부 이벤트 호출
end;


procedure TMenuPn.SetPopupMenu(Value: TPopupMenu);
begin
  FPopupMenu := Value;
end;

procedure TMenuPn.WndProc(var Message: TMessage);
var
  P: TPoint;
begin
  inherited;
  if (Message.Msg = WM_RBUTTONDOWN) and Assigned(FPopupMenu) then
  begin
    GetCursorPos(P);
    FPopupMenu.PopupComponent := Self;
    FPopupMenu.Popup(P.X, P.Y);
  end;
end;


end.
