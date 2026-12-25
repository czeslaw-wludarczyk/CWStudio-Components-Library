//////////////////////////////////////////////////////////////////////////
//
//   CWStudio Components Library
//   Created by Czesław Włudarczyk 2026 CWStudio
//
//   LICENSE: MIT
//   Free to use, modify and distribute in any project, commercial or
//   non-commercial, provided that the copyright notice and this license
//   text are preserved. See the LICENSE file for the full MIT terms.
//
//   ATTRIBUTION REQUIRED:
//   Any application built using CWStudio components MUST include
//   visible information about the author of the components inside
//   the application (e.g. in the About box, credits screen, or
//   splash screen), for example:
//
//       "Uses CWStudio components by Czesław Włudarczyk"
//
//   THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND.
//
//////////////////////////////////////////////////////////////////////////
unit CWSEdit;

// Disable Range Check and Overflow Check
// to protect the app from cast errors inside VCL code with taCenter text.
{$R-}
{$Q-}

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.GDIPAPI, Winapi.GDIPOBJ,
  System.SysUtils, System.Classes, System.Types, System.Math,
  Vcl.Controls, Vcl.Graphics, Vcl.StdCtrls, Vcl.Forms, Vcl.Menus, Vcl.ImgList, System.UITypes;

type
  // Button style shared by TCWSEdit and the masked TCWSEditMask. Declared once
  // here, in the plain-edit unit; CWSEditMask reuses it through "uses CWSEdit",
  // the same way Vcl.Mask reuses types declared in Vcl.StdCtrls.
  TCWSEditButtonStyle = (ebsNone, ebsClear, ebsSearch, ebsPassword, ebsCustom);

  TCWSBufferedEdit = class(TEdit)
  private
    FSelectionColor: TColor;
    FSelectionTextColor: TColor;
    FUseCustomSelection: Boolean;
    FInnerLeftMargin: Integer;
    FDisabledTextColor: TColor;
    procedure SetDisabledTextColor(const Value: TColor);
    procedure PaintCustomSelection;
    procedure ApplyInnerMargins;
    { Password mode is painted by us, not by the EDIT control. Windows draws
      the mask character on the text baseline like any other letter, so a
      bullet (U+25CF) sits visibly below the middle of the line while '*'
      floats above it. We keep every horizontal position the control uses
      (EM_POSFROMCHAR + the same font, so caret and hit-testing still match)
      and only move the glyph vertically: its ink box is centred on the
      middle of the line box — the caret's centre, and with it the centre
      of the plain text shown when the password is revealed (WinUI 3
      PasswordBox). Works for any PasswordChar, measured per glyph. }
    function IsTextMasked: Boolean;
    function MaskedGlyphOffset(DC: HDC; Ch: Char): Integer;
    procedure PaintMaskedText(DC: HDC);
    procedure RepaintMaskedText;
  protected
    procedure DoStyleElementsChanged; override;
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure WMEraseBkgnd(var Msg: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMSize(var Msg: TWMSize); message WM_SIZE;
    procedure CMFontChanged(var Msg: TMessage); message CM_FONTCHANGED;
    procedure WndProc(var Message: TMessage); override;
  public
    constructor Create(AOwner: TComponent); override;
    { Text color while disabled. clNone (default) = drawn by Windows. }
    property DisabledTextColor: TColor read FDisabledTextColor write SetDisabledTextColor;
  end;

  TCWSEdit = class(TCustomControl)
  private
    FEdit: TCWSBufferedEdit;
    FBuffer: TBitmap;
    FLabel: string;
    FText: string;
    FFocused: Boolean;
    FCornerRadius: Single;
    FBorderColor: TColor;
    FBackgroundColor: TColor;
    FBackgroundHoverColor: TColor;
    FBackgroundFocusColor: TColor;
    FDisabledColor: TColor;
    FDisabledBorderColor: TColor;
    FLabelColor: TColor;
    FAccentColor: TColor;
    FHovered: Boolean;
    FAutoSizeHeight: Boolean;
    FAutoSelect: Boolean;
    FReadOnly: Boolean;
    FPasswordChar: Char;
    FMaxLength: Integer;
    FTextHint: string;
    FNumbersOnly: Boolean;
    FCharCase: TEditCharCase;
    FHideSelection: Boolean;
    FSelectionColor: TColor;
    FSelectionTextColor: TColor;
    FAlignment: TAlignment;
    FButtonStyle: TCWSEditButtonStyle;
    FButtonIconColor: TColor;
    FButtonHoverColor: TColor;
    FButtonPressedColor: TColor;
    FButtonHovered: Boolean;
    FButtonPressed: Boolean;
    FButtonIcon: TPicture;
    FButtonIconSize: Integer;
    FImages: TCustomImageList;
    FImageIndex: TImageIndex;
    FOnSearchClick: TNotifyEvent;
    FOnButtonClick: TNotifyEvent;
    FOnChange: TNotifyEvent;
    FOnKeyPress: TKeyPressEvent;
    FOnKeyDown: TKeyEvent;
    FOnKeyUp: TKeyEvent;
    FOnClick: TNotifyEvent;
    FOnDblClick: TNotifyEvent;
    FOnEnter: TNotifyEvent;
    FOnExit: TNotifyEvent;
    FOnMouseDown: TMouseEvent;
    FOnMouseUp: TMouseEvent;
    FOnMouseMove: TMouseMoveEvent;
    FOnMouseEnter: TNotifyEvent;
    FOnMouseLeave: TNotifyEvent;
    FOnContextPopup: TContextPopupEvent;

    procedure SetLabel(const Value: string);
    procedure SetLabelColor(const Value: TColor);
    procedure SetText(const Value: string);
    procedure SetCornerRadius(const Value: Single);
    procedure SetAccentColor(const Value: TColor);
    procedure SetBackgroundColor(const Value: TColor);
    procedure SetDisabledColor(const Value: TColor);
    procedure SetDisabledBorderColor(const Value: TColor);
    procedure SetReadOnly(const Value: Boolean);
    procedure SetPasswordChar(const Value: Char);
    procedure SetMaxLength(const Value: Integer);
    procedure SetAutoSelect(const Value: Boolean);
    procedure SetAutoSizeHeight(const Value: Boolean);
    procedure SetTextHint(const Value: string);
    procedure SetNumbersOnly(const Value: Boolean);
    procedure SetCharCase(const Value: TEditCharCase);
    procedure SetHideSelection(const Value: Boolean);
    procedure SetSelectionColor(const Value: TColor);
    procedure SetSelectionTextColor(const Value: TColor);
    procedure SetAlignment(const Value: TAlignment);
    procedure SetButtonStyle(const Value: TCWSEditButtonStyle);
    procedure SetButtonIconColor(const Value: TColor);
    procedure SetButtonHoverColor(const Value: TColor);
    procedure SetButtonPressedColor(const Value: TColor);
    procedure SetButtonIcon(const Value: TPicture);
    procedure SetButtonIconSize(const Value: Integer);
    procedure SetImages(const Value: TCustomImageList);
    procedure SetImageIndex(const Value: TImageIndex);
    procedure ButtonIconChanged(Sender: TObject);
    procedure EditChange(Sender: TObject);
    procedure EditKeyPress(Sender: TObject; var Key: Char);
    procedure EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure EditKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure EditClick(Sender: TObject);
    procedure EditDblClick(Sender: TObject);
    procedure EditEnter(Sender: TObject);
    procedure EditExit(Sender: TObject);
    procedure EditMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure EditMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure EditMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure EditContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
    procedure CMMouseEnter(var Msg: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Msg: TMessage); message CM_MOUSELEAVE;
    procedure CMFontChanged(var Msg: TMessage); message CM_FONTCHANGED;
    procedure CMParentFontChanged(var Msg: TMessage); message CM_PARENTFONTCHANGED;
    procedure CMEnabledChanged(var Msg: TMessage); message CM_ENABLEDCHANGED;
    procedure WMContextMenu(var Msg: TWMContextMenu); message WM_CONTEXTMENU;
    procedure WMEraseBkgnd(var Msg: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMPaint(var Msg: TWMPaint); message WM_PAINT;
    procedure WMLButtonDown(var Msg: TWMLButtonDown); message WM_LBUTTONDOWN;
    procedure WMCancelMode(var Msg: TMessage); message WM_CANCELMODE;
    procedure SyncEditFont;
    procedure SkipExplicitFont(Reader: TReader);
    procedure UpdateEditPosition;
    function GetCurrentBgColor: TColor;
    function GetCurrentBorderColor: TColor;
    procedure ApplyStateChange;
    procedure SetBackgroundFocusColor(const Value: TColor);
    procedure SetBackgroundHoverColor(const Value: TColor);
    procedure SetBorderColor(const Value: TColor);
    procedure EnsureBuffer;
    function GetText: string;
    function GetParentBgColor: TColor;
    procedure DrawParentBackground(DC: HDC; ARadius: Single);
    procedure AdjustHeight;
    function GetSelStart: Integer;
    procedure SetSelStart(const Value: Integer);
    function GetSelLength: Integer;
    procedure SetSelLength(const Value: Integer);
    function GetSelText: string;
    procedure SetSelText(const Value: string);
    function GetButtonRect: TRect;
    procedure HandleButtonClick;
    procedure SetPasswordReveal(Reveal: Boolean);
    { Give the inner edit the focus WITHOUT TCustomEdit's AutoSelect kicking in.
      CM_ENTER calls SelectAll whenever a non-multiline edit becomes the active
      control, so a SetFocus issued from the button would select the whole
      text — on the ebsPassword reveal button that meant the password ended up
      fully selected instead of keeping the caret where the user left it. Used
      only for the button: a click on the frame, padding or label focuses the
      edit normally, so AutoSelect works as on Tab-in. }
    procedure FocusEditKeepCaret;
    function Scale(Value: Integer): Integer;
    function ScaleF(Value: Single): Single;
    function MakeGPColor(AColor: TColor; Alpha: Byte = 255): Cardinal;
    function CreateRoundRectPath(X, Y, W, H, R: Single): TGPGraphicsPath;
    procedure PaintToBuffer;
    procedure DrawIcon(G: TGPGraphics; Rect: TGPRectF; Style: TCWSEditButtonStyle);
  protected
    procedure SetStyleElements(const Value: TStyleElements); override;
    procedure DoStyleElementsChanged; override;
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
    procedure Resize; override;
    procedure CreateWnd; override;
    procedure Loaded; override;
    procedure DefineProperties(Filer: TFiler); override;
    procedure SetName(const Value: TComponentName); override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure SetEnabled(Value: Boolean); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure ChangeScale(M, D: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetFocus; override;
    function Focused: Boolean; override;
    procedure Clear;
    procedure ClearSelection;
    procedure CopyToClipboard;
    procedure CutToClipboard;
    procedure PasteFromClipboard;
    procedure SelectAll;
    procedure Undo;
    property SelStart: Integer read GetSelStart write SetSelStart;
    property SelLength: Integer read GetSelLength write SetSelLength;
    property SelText: string read GetSelText write SetSelText;
  published
    property ButtonStyle: TCWSEditButtonStyle read FButtonStyle write SetButtonStyle default ebsNone;
    property ButtonIconColor: TColor read FButtonIconColor write SetButtonIconColor default $606060;
    property ButtonHoverColor: TColor read FButtonHoverColor write SetButtonHoverColor default $E5E5E5;
    property ButtonPressedColor: TColor read FButtonPressedColor write SetButtonPressedColor default $D9D9D9;
    property ButtonIcon: TPicture read FButtonIcon write SetButtonIcon;
    property ButtonIconSize: Integer read FButtonIconSize write SetButtonIconSize default 0;
    property Images: TCustomImageList read FImages write SetImages;
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex default -1;
    property OnSearchClick: TNotifyEvent read FOnSearchClick write FOnSearchClick;
    property OnButtonClick: TNotifyEvent read FOnButtonClick write FOnButtonClick;
    property Text: string read GetText write SetText;
    property LabelText: string read FLabel write SetLabel;
    property CornerRadius: Single read FCornerRadius write SetCornerRadius;
    property AccentColor: TColor read FAccentColor write SetAccentColor default $D47800;
    property BackgroundColor: TColor read FBackgroundColor write SetBackgroundColor default clWhite;
    property BackgroundHoverColor: TColor read FBackgroundHoverColor write SetBackgroundHoverColor default $F9F9F9;
    property BackgroundFocusColor: TColor read FBackgroundFocusColor write SetBackgroundFocusColor default clWhite;
    property DisabledColor: TColor read FDisabledColor write SetDisabledColor default $F7F7F7;
    property DisabledBorderColor: TColor read FDisabledBorderColor write SetDisabledBorderColor default $E0E0E0;
    property BorderColor: TColor read FBorderColor write SetBorderColor default $D6D6D6;
    property LabelColor: TColor read FLabelColor write SetLabelColor default $606060;
    property ReadOnly: Boolean read FReadOnly write SetReadOnly default False;
    property PasswordChar: Char read FPasswordChar write SetPasswordChar default #0;
    property MaxLength: Integer read FMaxLength write SetMaxLength default 0;
    property AutoSizeHeight: Boolean read FAutoSizeHeight write SetAutoSizeHeight default True;
    property AutoSelect: Boolean read FAutoSelect write SetAutoSelect default True;
    property TextHint: string read FTextHint write SetTextHint;
    property NumbersOnly: Boolean read FNumbersOnly write SetNumbersOnly default False;
    property CharCase: TEditCharCase read FCharCase write SetCharCase default ecNormal;
    property HideSelection: Boolean read FHideSelection write SetHideSelection default True;
    property SelectionColor: TColor read FSelectionColor write SetSelectionColor default clNone;
    property SelectionTextColor: TColor read FSelectionTextColor write SetSelectionTextColor default clNone;
    property Alignment: TAlignment read FAlignment write SetAlignment default taLeftJustify;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnKeyPress: TKeyPressEvent read FOnKeyPress write FOnKeyPress;
    property OnKeyDown: TKeyEvent read FOnKeyDown write FOnKeyDown;
    property OnKeyUp: TKeyEvent read FOnKeyUp write FOnKeyUp;
    property OnClick: TNotifyEvent read FOnClick write FOnClick;
    property OnDblClick: TNotifyEvent read FOnDblClick write FOnDblClick;
    property OnEnter: TNotifyEvent read FOnEnter write FOnEnter;
    property OnExit: TNotifyEvent read FOnExit write FOnExit;
    property OnMouseDown: TMouseEvent read FOnMouseDown write FOnMouseDown;
    property OnMouseUp: TMouseEvent read FOnMouseUp write FOnMouseUp;
    property OnMouseMove: TMouseMoveEvent read FOnMouseMove write FOnMouseMove;
    property OnMouseEnter: TNotifyEvent read FOnMouseEnter write FOnMouseEnter;
    property OnMouseLeave: TNotifyEvent read FOnMouseLeave write FOnMouseLeave;
    property OnContextPopup: TContextPopupEvent read FOnContextPopup write FOnContextPopup;
    property Align;
    property Anchors;
    property Constraints;
    property Cursor;
    property DragCursor;
    property DragKind;
    property DragMode;
    property Enabled;
    property Font;
    property ParentFont;
    property StyleElements;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Visible;
  end;

{ Windows draws the text of a disabled EDIT in COLOR_GRAYTEXT and ignores the
  text color it is given, so an inner edit with its own disabled text color is
  painted by us. Shared by the inner edits of TCWSComboBox and TCWSDatePicker. }

{ True if AEdit is disabled and its text has to be painted in AColor
  (clNone = leave it to Windows). }
function CWSUsesDisabledTextColor(AEdit: TCustomEdit; AColor: TColor): Boolean;
{ Call from WndProc, before inherited, for WM_PAINT. True = message handled. }
function CWSPaintDisabledEdit(AEdit: TCustomEdit; AColor: TColor;
  var Message: TMessage): Boolean;

implementation

type
  TControlAccess = class(TControl);

{ Height of a glyph's ink top above the baseline, or 0 when it cannot be
  measured. }
function GlyphTopAboveBaseline(DC: HDC; Ch: Char): Integer;
var
  GM: TGlyphMetrics;
  M: TMat2;
begin
  Result := 0;
  FillChar(M, SizeOf(M), 0);
  M.eM11.value := 1;
  M.eM22.value := 1;
  if GetGlyphOutline(DC, Ord(Ch), GGO_METRICS, GM, 0, nil, M) <> GDI_ERROR then
    Result := Max(GM.gmptGlyphOrigin.Y, 0);
end;

{ Height above the baseline of the text's optical centre, used both to place
  the text in the control and to place the password glyphs on it, so the two
  line up when the password is revealed. A password is mostly lower-case, so
  the middle of the capitals alone reads too high against it; the centre is
  taken halfway between the x-height and cap-height middles. The line box
  (tmHeight) is not used: it includes the internal leading above the
  capitals, so its middle lies ~0.1 em higher than the text. Heights come
  from the rendered 'H' and 'x' glyphs, because OUTLINETEXTMETRIC's
  otmsCapEmHeight / otmsXHeight are unreliable (Segoe UI reports 7 px and
  3 px for a 9 px capital and a 7 px x-height). Falls back to the line-box
  centre when the glyphs cannot be measured. }
function TextCentreAboveBaseline(DC: HDC; const TM: TTextMetric): Double;
var
  CapH, XH: Integer;
begin
  CapH := GlyphTopAboveBaseline(DC, 'H');
  XH := GlyphTopAboveBaseline(DC, 'x');
  if (CapH > 0) and (XH > 0) then
    Result := (CapH + XH) / 4
  else if CapH > 0 then
    Result := CapH / 2
  else
    Result := TM.tmAscent - TM.tmHeight / 2;
end;

{ Top of the line box that puts the text's optical centre on the middle of
  an area AreaHeight pixels tall - where the inner edit is placed. A
  half-pixel tie goes down, as in the WinUI 3 TextBox: at the default 32 px
  height and Segoe UI 10 pt the baseline lands 20 px from the top and the
  x-height fills rows 13..19, the WinUI layout to the pixel. Falls back to
  centring the line box when the font cannot be measured. }
function CentredTextTop(DC: HDC; AreaHeight, TextHeight: Integer): Integer;
var
  TM: TTextMetric;
begin
  if GetTextMetrics(DC, TM) then
    Result := Floor(AreaHeight / 2 + TextCentreAboveBaseline(DC, TM) - TM.tmAscent + 0.5)
  else
    Result := (AreaHeight - TextHeight) div 2;
end;

  { Uniscribe - the RTL has no unit for it }

const
  usp10 = 'usp10.dll';
  SSA_FALLBACK = $00000020;
  SSA_GLYPHS   = $00000080;
  SSA_LINK     = $00001000;

function ScriptStringAnalyse(DC: HDC; Str: Pointer; StrLen, GlyphLen,
  Charset: Integer; Flags: DWORD; ReqWidth: Integer; Control, State, Dx,
  TabDef, InClass: Pointer; out Analysis: Pointer): HRESULT; stdcall;
  external usp10;
function ScriptStringOut(Analysis: Pointer; X, Y: Integer; Options: UINT;
  Rect: PRect; MinSel, MaxSel: Integer; Disabled: BOOL): HRESULT; stdcall;
  external usp10;
function ScriptStringFree(var Analysis: Pointer): HRESULT; stdcall;
  external usp10;

function CWSUsesDisabledTextColor(AEdit: TCustomEdit; AColor: TColor): Boolean;
begin
  // Empty text keeps the native path (TextHint). So does right-to-left
  // reading, and a VCL style that is to decide about the text (seFont).
  Result := (AColor <> clNone) and AEdit.HandleAllocated
    and not IsWindowEnabled(AEdit.Handle)
    and (GetWindowTextLength(AEdit.Handle) > 0)
    and not AEdit.UseRightToLeftReading
    and not ((seFont in AEdit.StyleElements)
      and TControlAccess(AEdit).IsCustomStyleActive);
end;

procedure PaintDisabledText(AEdit: TCustomEdit; AColor: TColor; DC: HDC);
var
  Wnd: HWND;
  FmtRect: TRect;
  BgBrush: HBRUSH;
  EditFont: HFONT;
  Pos: LRESULT;
  S: string;
  SavedDC: Integer;
  Analysis: Pointer;
begin
  Wnd := AEdit.Handle;
  SendMessage(Wnd, EM_GETRECT, 0, LPARAM(@FmtRect));
  SavedDC := SaveDC(DC);
  try
    // Background: ask for the brush the way a disabled EDIT does, so Color and
    // an active VCL style (seClient) work as in the native painting.
    BgBrush := HBRUSH(SendMessage(GetParent(Wnd), WM_CTLCOLORSTATIC,
      WPARAM(DC), LPARAM(Wnd)));
    if BgBrush = 0 then
      BgBrush := AEdit.Brush.Handle;
    Winapi.Windows.FillRect(DC, AEdit.ClientRect, BgBrush);
    IntersectClipRect(DC, FmtRect.Left, FmtRect.Top, FmtRect.Right, FmtRect.Bottom);

    EditFont := SendMessage(Wnd, WM_GETFONT, 0, 0);
    if EditFont <> 0 then
      SelectObject(DC, EditFont);
    SetBkMode(DC, TRANSPARENT);
    Winapi.Windows.SetTextColor(DC, ColorToRGB(AColor));
    // Position of the first character: includes alignment, margins and
    // horizontal scrolling.
    Pos := SendMessage(Wnd, EM_POSFROMCHAR, 0, 0);
    // The text of the window, not the Text property: in a TMaskEdit that one
    // can leave out the mask's literals and blanks.
    SetLength(S, GetWindowTextLength(Wnd));
    SetLength(S, GetWindowText(Wnd, PChar(S), Length(S) + 1));
    if S = '' then
      Exit;
    // Uniscribe, as in the EDIT control. TextOut does not kern, so the letters
    // would move when the control is disabled.
    Analysis := nil;
    if Succeeded(ScriptStringAnalyse(DC, PChar(S), Length(S),
      Length(S) * 3 div 2 + 16, -1, SSA_GLYPHS or SSA_FALLBACK or SSA_LINK,
      0, nil, nil, nil, nil, nil, Analysis)) then
    try
      ScriptStringOut(Analysis, SmallInt(LoWord(Pos)), SmallInt(HiWord(Pos)),
        0, nil, 0, 0, False);
    finally
      ScriptStringFree(Analysis);
    end
    else
      Winapi.Windows.TextOut(DC, SmallInt(LoWord(Pos)), SmallInt(HiWord(Pos)),
        PChar(S), Length(S));
  finally
    RestoreDC(DC, SavedDC);
  end;
end;

function CWSPaintDisabledEdit(AEdit: TCustomEdit; AColor: TColor;
  var Message: TMessage): Boolean;
var
  PS: TPaintStruct;
  DC: HDC;
begin
  Result := (Message.Msg = WM_PAINT) and CWSUsesDisabledTextColor(AEdit, AColor);
  if not Result then
    Exit;
  if Message.WParam <> 0 then
    PaintDisabledText(AEdit, AColor, HDC(Message.WParam))
  else
  begin
    DC := BeginPaint(AEdit.Handle, PS);
    try
      PaintDisabledText(AEdit, AColor, DC);
    finally
      EndPaint(AEdit.Handle, PS);
    end;
  end;
  Message.Result := 0;
end;

  { TCWSBufferedEdit }

constructor TCWSBufferedEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FDisabledTextColor := clNone;
end;

procedure TCWSBufferedEdit.SetDisabledTextColor(const Value: TColor);
begin
  if FDisabledTextColor = Value then
    Exit;
  FDisabledTextColor := Value;
  if HandleAllocated and not IsWindowEnabled(Handle) then
    Invalidate;
end;

procedure TCWSBufferedEdit.DoStyleElementsChanged;
begin
  { Style colours are read on every paint, so repainting is enough. The default
    creates a new window instead, which drops focus, selection and the
    in-place editor. }
  if (StyleName = '') and HandleAllocated then
    RedrawWindow(Handle, nil, 0,
      RDW_INVALIDATE or RDW_ERASE or RDW_FRAME or RDW_ALLCHILDREN)
  else
    inherited;
end;

procedure TCWSBufferedEdit.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.ExStyle := Params.ExStyle or WS_EX_COMPOSITED;
end;

procedure TCWSBufferedEdit.ApplyInnerMargins;
begin
  // Reapply the inner edit margins. On font change, size change,
  // or handle recreate VCL may reset EM_SETMARGINS — therefore
  // we call this from WM_SIZE, CM_FONTCHANGED and CreateWnd.
  if HandleAllocated then
    SendMessage(Handle, EM_SETMARGINS,
      EC_LEFTMARGIN or EC_RIGHTMARGIN,
      MakeLong(Word(FInnerLeftMargin), 0));
end;

procedure TCWSBufferedEdit.CreateWnd;
begin
  inherited;
  ApplyInnerMargins;
end;

procedure TCWSBufferedEdit.WMSize(var Msg: TWMSize);
begin
  inherited;
  ApplyInnerMargins;
end;

procedure TCWSBufferedEdit.CMFontChanged(var Msg: TMessage);
begin
  inherited;
  ApplyInnerMargins;
end;

procedure TCWSBufferedEdit.WMEraseBkgnd(var Msg: TWMEraseBkgnd);
begin
  Msg.Result := 1;
end;

function TCWSBufferedEdit.IsTextMasked: Boolean;
begin
  // Empty text keeps the native path, so the cue banner (TextHint) is
  // still drawn by Windows.
  Result := HandleAllocated
    and (SendMessage(Handle, EM_GETPASSWORDCHAR, 0, 0) <> 0)
    and (GetWindowTextLength(Handle) > 0);
end;

function TCWSBufferedEdit.MaskedGlyphOffset(DC: HDC; Ch: Char): Integer;
var
  TM: TTextMetric;
  GM: TGlyphMetrics;
  M: TMat2;
  InkAboveBaseline: Double;
begin
  // Vertical shift that puts the glyph's ink centre on the optical centre of
  // the text (TextCentreAboveBaseline). gmptGlyphOrigin.Y is the ink top above
  // the baseline.
  Result := 0;
  if not GetTextMetrics(DC, TM) then
    Exit;
  FillChar(M, SizeOf(M), 0);
  M.eM11.value := 1;
  M.eM22.value := 1;
  if GetGlyphOutline(DC, Ord(Ch), GGO_METRICS, GM, 0, nil, M) = GDI_ERROR then
    Exit;
  if GM.gmBlackBoxY = 0 then
    Exit;
  InkAboveBaseline := GM.gmptGlyphOrigin.Y - GM.gmBlackBoxY / 2;
  // Screen Y grows downwards: ink above the target needs a positive
  // (downward) shift, ink below it a negative one. A half-pixel tie goes
  // up — a solid disc reads heavier, so it looks lower than it is.
  Result := Ceil(InkAboveBaseline - TextCentreAboveBaseline(DC, TM) - 0.5);
end;

procedure TCWSBufferedEdit.PaintMaskedText(DC: HDC);
var
  FmtRect, SelRect: TRect;
  HFontToUse, OldFont: HFONT;
  PwdChar: Char;
  Masked, SelStr: string;
  StartPos, EndPos: DWORD;
  SelS, SelE: Integer;
  X0, X1, X2, Y: Integer;
  Sz: TSize;
  SelBrush: HBRUSH;
  SavedDC: Integer;
begin
  PwdChar := Char(SendMessage(Handle, EM_GETPASSWORDCHAR, 0, 0));
  Masked := StringOfChar(PwdChar, GetWindowTextLength(Handle));
  SendMessage(Handle, EM_GETRECT, 0, LPARAM(@FmtRect));

  SavedDC := SaveDC(DC);
  try
    // Background: the same brush VCL hands the control in WM_CTLCOLOR*.
    Winapi.Windows.FillRect(DC, ClientRect, Brush.Handle);
    IntersectClipRect(DC, FmtRect.Left, FmtRect.Top, FmtRect.Right, FmtRect.Bottom);

    HFontToUse := SendMessage(Handle, WM_GETFONT, 0, 0);
    if HFontToUse = 0 then
      HFontToUse := Font.Handle;
    OldFont := SelectObject(DC, HFontToUse);

    // X of the first character, already reflecting alignment, margins and
    // horizontal scrolling (negative when scrolled out on the left).
    X0 := SmallInt(LoWord(SendMessage(Handle, EM_POSFROMCHAR, 0, 0)));
    Y := FmtRect.Top + MaskedGlyphOffset(DC, PwdChar);

    SetBkMode(DC, TRANSPARENT);
    if IsWindowEnabled(Handle) then
      Winapi.Windows.SetTextColor(DC, ColorToRGB(Font.Color))
    else
      Winapi.Windows.SetTextColor(DC, GetSysColor(COLOR_GRAYTEXT));
    Winapi.Windows.TextOut(DC, X0, Y, PChar(Masked), Length(Masked));

    // Selection — shown while focused, or always with ES_NOHIDESEL,
    // exactly when the native control would show it.
    SendMessage(Handle, EM_GETSEL, WPARAM(@StartPos), LPARAM(@EndPos));
    SelS := Min(Integer(StartPos), Length(Masked));
    SelE := Min(Integer(EndPos), Length(Masked));
    if (SelE > SelS) and ((GetFocus = Handle) or
      (GetWindowLong(Handle, GWL_STYLE) and ES_NOHIDESEL <> 0)) then
    begin
      GetTextExtentPoint32(DC, PChar(Masked), SelS, Sz);
      X1 := X0 + Sz.cx;
      GetTextExtentPoint32(DC, PChar(Masked), SelE, Sz);
      X2 := X0 + Sz.cx;
      SelRect := Rect(X1, 0, X2, ClientHeight);

      if FUseCustomSelection and (FSelectionColor <> clNone) then
        SelBrush := CreateSolidBrush(ColorToRGB(FSelectionColor))
      else
        SelBrush := CreateSolidBrush(ColorToRGB(clHighlight));
      Winapi.Windows.FillRect(DC, SelRect, SelBrush);
      DeleteObject(SelBrush);

      if FUseCustomSelection and (FSelectionTextColor <> clNone) then
        Winapi.Windows.SetTextColor(DC, ColorToRGB(FSelectionTextColor))
      else
        Winapi.Windows.SetTextColor(DC, ColorToRGB(clHighlightText));
      SelStr := Copy(Masked, SelS + 1, SelE - SelS);
      Winapi.Windows.TextOut(DC, X1, Y, PChar(SelStr), Length(SelStr));
    end;

    SelectObject(DC, OldFont);
  finally
    RestoreDC(DC, SavedDC);
  end;
end;

procedure TCWSBufferedEdit.RepaintMaskedText;
begin
  // The EDIT control also draws outside WM_PAINT (typing, selecting with
  // the mouse or keyboard, focus changes). Repaint synchronously right
  // after such a message, so its baseline-placed glyphs never reach the
  // screen.
  if IsTextMasked or CWSUsesDisabledTextColor(Self, FDisabledTextColor) then
  begin
    InvalidateRect(Handle, nil, False);
    UpdateWindow(Handle);
  end;
end;

procedure TCWSBufferedEdit.WndProc(var Message: TMessage);
var
  StartPos, EndPos: DWORD;
  PS: TPaintStruct;
  DC: HDC;
begin
  if (Message.Msg = WM_PAINT) and not IsTextMasked and
    CWSPaintDisabledEdit(Self, FDisabledTextColor, Message) then
    Exit;

  if (Message.Msg = WM_PAINT) and IsTextMasked then
  begin
    if Message.WParam <> 0 then
      PaintMaskedText(HDC(Message.WParam))
    else
    begin
      DC := BeginPaint(Handle, PS); // hides the caret until EndPaint
      try
        PaintMaskedText(DC);
      finally
        EndPaint(Handle, PS);
      end;
    end;
    Message.Result := 0;
    Exit;
  end;

  inherited WndProc(Message);

  if HandleAllocated then
    case Message.Msg of
      WM_CHAR, WM_KEYDOWN, WM_SETTEXT, WM_CUT, WM_PASTE, WM_CLEAR, WM_UNDO,
      EM_UNDO, EM_REPLACESEL, EM_SETSEL, WM_SETFOCUS, WM_KILLFOCUS, WM_ENABLE,
      WM_LBUTTONDOWN, WM_LBUTTONUP, WM_LBUTTONDBLCLK:
        RepaintMaskedText;
      WM_MOUSEMOVE, WM_TIMER:
        // drag-selection and its auto-scroll timer
        if GetCapture = Handle then
          RepaintMaskedText;
    end;

  if (Message.Msg = WM_PAINT) and FUseCustomSelection and Focused then
  begin
    // Get selection start and end safely (DWORD)
    SendMessage(Handle, EM_GETSEL, UIntPtr(@StartPos), UIntPtr(@EndPos));
    if EndPos > StartPos then // Odpowiednik (SelLength > 0)
      PaintCustomSelection;
  end;
end;

procedure TCWSBufferedEdit.PaintCustomSelection;
var
  DC: HDC;
  StartPos, EndPos: DWORD;
  SelS, SelL: Integer;
  Pos: LRESULT;
  X1, X2, Y: Integer;
  SelRect: TRect;
  BgBrush: HBRUSH;
  OldFont, HFontToUse: HFONT;
  TextSize, SelSize: TSize;
  SelStr: string;
  ActualPwdChar: Char;
  ResX: LongInt;
  TextLen: Integer;
  Buffer: array of Char;
begin
  // 1. Safe selection-range fetch via WinAPI
  SendMessage(Handle, EM_GETSEL, UIntPtr(@StartPos), UIntPtr(@EndPos));
  SelS := StartPos;
  SelL := EndPos - StartPos;

  if SelL <= 0 then
    Exit;

  // Hide the system caret during our own drawing. Otherwise FillRect
  // could cover the caret that was just visible (Windows doesn't know
  // we are painting outside its WM_PAINT cycle) — with taCenter the caret lands
  // in the middle of the selection, so the problem is most visible. After
  // painting is done ShowCaret restores the correct blinking.
  HideCaret(Handle);

  DC := GetDC(Handle);
  try
    HFontToUse := SendMessage(Handle, WM_GETFONT, 0, 0);
    if HFontToUse = 0 then
      HFontToUse := Font.Handle;
    OldFont := SelectObject(DC, HFontToUse);

    ActualPwdChar := Char(SendMessage(Handle, EM_GETPASSWORDCHAR, 0, 0));

    // 2. Safe X1 position fetch
    Pos := SendMessage(Handle, EM_POSFROMCHAR, SelS, 0);
    if NativeInt(Pos) = -1 then // Removed: or (Pos = $FFFFFFFF)
      Exit;

    ResX := Pos and $FFFF;
    if ResX >= $8000 then
      X1 := ResX - $10000
    else
      X1 := ResX;

    // 3. SAFE TEXT FETCH VIA WINAPI (instead of S := Text)
    TextLen := SendMessage(Handle, WM_GETTEXTLENGTH, 0, 0);
    if TextLen > 0 then
    begin
      SetLength(Buffer, TextLen + 1);
      SendMessage(Handle, WM_GETTEXT, TextLen + 1, LPARAM(@Buffer[0]));
    end;

    // 4. Build the selected text string
    if ActualPwdChar <> #0 then
      SelStr := StringOfChar(ActualPwdChar, SelL)
    else
    begin
      if (TextLen > 0) and (SelS < TextLen) then
      begin
        if SelS + SelL > TextLen then
          SelL := TextLen - SelS;
        SetString(SelStr, PChar(@Buffer[SelS]), SelL);
      end
      else
        SelStr := '';
    end;

    // 5. X2 position - precisely computed by measuring the width
    //    of the selected fragment (TextOut/Windows uses the same metric).
    //    The previous use of EM_POSFROMCHAR for the char AFTER the selection
    //    gave a result slightly narrower than the selection drawn natively by
    //    Windows — as a result a thin blue strip remained visible on the right
    //    strip of the original system selection.
    if Length(SelStr) > 0 then
    begin
      GetTextExtentPoint32(DC, PChar(SelStr), Length(SelStr), SelSize);
      X2 := X1 + SelSize.cx;
    end
    else
      X2 := X1;

    // 6. Draw the background and the text
    //    SelRect expanded vertically to the full client height — Windows
    //    natively paints the selection over the full edit height, so
    //    we cover it fully (eliminates "sticking out" pixels at top/bottom).
    //    +1 px margin on the right cancels any subpixel differences
    //    (ClearType / italic / kerning ostatniego znaku).
    GetTextExtentPoint32(DC, PChar('Ag'), 2, TextSize);
    Y := (ClientHeight - TextSize.cy) div 2;
    SelRect := Rect(X1, 0, X2 + 1, ClientHeight);

    if FSelectionColor <> clNone then
      BgBrush := CreateSolidBrush(ColorToRGB(FSelectionColor))
    else
      BgBrush := CreateSolidBrush(ColorToRGB(clHighlight));

    Winapi.Windows.FillRect(DC, SelRect, BgBrush);
    DeleteObject(BgBrush);

    SetBkMode(DC, TRANSPARENT);

    if FSelectionTextColor <> clNone then
      Winapi.Windows.SetTextColor(DC, ColorToRGB(FSelectionTextColor))
    else
      Winapi.Windows.SetTextColor(DC, ColorToRGB(clHighlightText));

    if Length(SelStr) > 0 then
      Winapi.Windows.TextOut(DC, X1, Y, PChar(SelStr), Length(SelStr));

    SelectObject(DC, OldFont);
  finally
    ReleaseDC(Handle, DC);
    ShowCaret(Handle);
  end;
end;

{ TCWSEdit }

procedure TCWSEdit.DoStyleElementsChanged;
begin
  { Style colours are read on every paint, so repainting is enough. The default
    creates a new window instead, which drops focus, selection and the
    in-place editor. }
  if (StyleName = '') and HandleAllocated then
    RedrawWindow(Handle, nil, 0,
      RDW_INVALIDATE or RDW_ERASE or RDW_FRAME or RDW_ALLCHILDREN)
  else
    inherited;
end;

constructor TCWSEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  Width := 120;
  Height := 32;
  TabStop := True;
  Cursor := crIBeam;
  FBuffer := TBitmap.Create;
  FBuffer.PixelFormat := pf32bit;
  FCornerRadius := 4;
  FAccentColor := $D47800;
  FBackgroundColor := clWhite;
  FBackgroundHoverColor := $F9F9F9;
  FBackgroundFocusColor := clWhite;
  FDisabledColor := $F7F7F7;
  FDisabledBorderColor := $E0E0E0;
  FBorderColor := $D6D6D6;
  FLabelColor := $606060;
  FButtonStyle := ebsNone;
  FButtonIconColor := $606060;
  FButtonHoverColor := $E5E5E5;
  FButtonPressedColor := $D9D9D9;
  FButtonIconSize := 0; // 0 = auto (default behavior before this property was added)
  FAutoSizeHeight := True;
  FAutoSelect := True;
  FHideSelection := True;
  FSelectionColor := clNone;
  FSelectionTextColor := clNone;
  FAlignment := taLeftJustify;
  FCharCase := ecNormal;
  FImageIndex := -1;
  FButtonIcon := TPicture.Create;
  FButtonIcon.OnChange := ButtonIconChanged;
  FEdit := TCWSBufferedEdit.Create(Self);
  FEdit.Parent := Self;
  FEdit.BorderStyle := bsNone;
  FEdit.ParentFont := False;
  FEdit.Font.Assign(Font);
  FEdit.Color := FBackgroundColor;
  FEdit.Alignment := FAlignment;
  FEdit.OnEnter := EditEnter;
  FEdit.OnExit := EditExit;
  FEdit.OnChange := EditChange;
  FEdit.OnKeyPress := EditKeyPress;
  FEdit.OnKeyDown := EditKeyDown;
  FEdit.OnKeyUp := EditKeyUp;
  FEdit.OnClick := EditClick;
  FEdit.OnDblClick := EditDblClick;
  FEdit.OnMouseDown := EditMouseDown;
  FEdit.OnMouseUp := EditMouseUp;
  FEdit.OnMouseMove := EditMouseMove;
  FEdit.OnContextPopup := EditContextPopup;
end;

destructor TCWSEdit.Destroy;
begin
  FButtonIcon.Free;
  FBuffer.Free;
  inherited;
end;

procedure TCWSEdit.SetStyleElements(const Value: TStyleElements);
begin
  inherited;
  { The inner edit has its own StyleElements. Without forwarding them a VCL
    style keeps painting it with its own text (seFont) and background
    (seClient) colours. }
  if Assigned(FEdit) then
    FEdit.StyleElements := Value;
end;

function TCWSEdit.GetButtonRect: TRect;
var
  BtnSize, Pad: Integer;
begin
  if FButtonStyle = ebsNone then
    Exit(Rect(0, 0, 0, 0));
  Pad := Scale(2);
  BtnSize := Height - (Pad * 2);
  Result := Rect(Width - BtnSize - Pad, Pad, Width - Pad, Height - Pad);
end;

procedure TCWSEdit.SetPasswordReveal(Reveal: Boolean);
var
  NewChar: Char;
  OldSelStart, OldSelLength: Integer;
  OldAutoSelect, OldEditAutoSelect: Boolean;
begin
  { Reveal/mask the text for the ebsPassword button. Nothing to do when no
    PasswordChar is configured — the text is plain anyway. }
  if (FEdit = nil) or (FButtonStyle <> ebsPassword) or (FPasswordChar = #0) then
    Exit;
  if Reveal then
    NewChar := #0
  else
    NewChar := FPasswordChar;
  if FEdit.PasswordChar = NewChar then
    Exit;

  // Setting PasswordChar does a RecreateWnd, which drops the edit's font and
  // its caret/selection — restore both, exactly like SetPasswordChar does.
  OldSelStart := FEdit.SelStart;
  OldSelLength := FEdit.SelLength;
  { RecreateWnd re-focuses the edit when it was focused (TWinControl.CMRecreateWnd),
    which runs the whole enter-focus path: TCustomEdit.CMEnter -> SelectAll and our
    EditEnter -> PostMessage(EM_SETSEL, 0, -1). The posted one lands after the
    restore below, so revealing the password left it fully selected instead of
    keeping the caret. Mute both for the duration of the recreate. }
  OldAutoSelect := FAutoSelect;
  OldEditAutoSelect := FEdit.AutoSelect;
  FAutoSelect := False;
  FEdit.AutoSelect := False;
  try
    FEdit.PasswordChar := NewChar;
    FEdit.Font.Assign(Font);
    FEdit.SelStart := OldSelStart;
    FEdit.SelLength := OldSelLength;
  finally
    FEdit.AutoSelect := OldEditAutoSelect;
    FAutoSelect := OldAutoSelect;
  end;
  UpdateEditPosition;
  Invalidate; // the eye icon draws the slash based on PasswordChar
end;

procedure TCWSEdit.FocusEditKeepCaret;
var
  OldSelStart, OldSelLength: Integer;
  OldAutoSelect, OldEditAutoSelect: Boolean;
begin
  if (FEdit = nil) or not FEdit.CanFocus then
    Exit;
  OldSelStart := FEdit.SelStart;
  OldSelLength := FEdit.SelLength;
  { Two independent select-all paths have to be muted:
      FEdit.AutoSelect — TCustomEdit.CMEnter calls SelectAll,
      Self.FAutoSelect — our EditEnter POSTS EM_SETSEL(0, -1); being posted, it
                         would arrive AFTER the caret restore below and win. }
  OldAutoSelect := FAutoSelect;
  OldEditAutoSelect := FEdit.AutoSelect;
  FAutoSelect := False;
  FEdit.AutoSelect := False;
  try
    FEdit.SetFocus;
  finally
    FEdit.AutoSelect := OldEditAutoSelect;
    FAutoSelect := OldAutoSelect;
  end;
  { Restore the caret explicitly: the focus change can run through a handle
    recreate (PasswordChar) or through Windows' own focus handling, both of
    which reset the selection to the start of the text. }
  FEdit.SelStart := OldSelStart;
  FEdit.SelLength := OldSelLength;
end;

procedure TCWSEdit.HandleButtonClick;
begin
  case FButtonStyle of
    ebsClear:
      begin
        FEdit.Text := '';
        FocusEditKeepCaret;
      end;
    ebsSearch: if Assigned(FOnSearchClick) then
        FOnSearchClick(Self);
    ebsPassword:
      { Reveal/mask is driven by MouseDown/MouseUp (hold-to-reveal), so here
        we only return the caret to the edit — at the position the user left it
        and WITHOUT selecting the password (see FocusEditKeepCaret). }
      FocusEditKeepCaret;
  end;
  if Assigned(FOnButtonClick) then
    FOnButtonClick(Self);
end;

{ Renders Images[AIndex] into a 32bpp premultiplied DIB that GDI+ can blend.

  An alpha image list (TVirtualImageList over a TImageCollection, SVG lists)
  blends onto the zeroed surface and leaves a correct alpha channel behind.
  A classic masked TImageList writes no alpha at all — the glyph would come out
  fully transparent, i.e. invisible — so its shape is recovered by drawing a
  second time over a different background: pixels that came out identical in
  both passes are opaque, the rest are transparent. }
function RenderImageListGlyph(AImages: TCustomImageList; AIndex: Integer): TBitmap;
var
  OnWhite: TBitmap;
  X, Y, W, H: Integer;
  PA, PB: PRGBQuad;
  HasAlpha: Boolean;
begin
  W := AImages.Width;
  H := AImages.Height;
  Result := TBitmap.Create;
  try
    Result.PixelFormat := pf32bit;
    Result.AlphaFormat := afPremultiplied;
    Result.SetSize(W, H);
    ZeroMemory(Result.ScanLine[H - 1], W * H * 4);
    AImages.Draw(Result.Canvas, 0, 0, AIndex);

    HasAlpha := False;
    for Y := 0 to H - 1 do
    begin
      PA := PRGBQuad(Result.ScanLine[Y]);
      for X := 0 to W - 1 do
      begin
        if PA^.rgbReserved <> 0 then begin HasAlpha := True; Break; end;
        Inc(PA);
      end;
      if HasAlpha then Break;
    end;
    if HasAlpha then Exit;

    OnWhite := TBitmap.Create;
    try
      OnWhite.PixelFormat := pf32bit;
      OnWhite.SetSize(W, H);
      OnWhite.Canvas.Brush.Color := clWhite;
      OnWhite.Canvas.FillRect(Rect(0, 0, W, H));
      AImages.Draw(OnWhite.Canvas, 0, 0, AIndex);
      for Y := 0 to H - 1 do
      begin
        PA := PRGBQuad(Result.ScanLine[Y]);
        PB := PRGBQuad(OnWhite.ScanLine[Y]);
        for X := 0 to W - 1 do
        begin
          if (PA^.rgbRed = PB^.rgbRed) and (PA^.rgbGreen = PB^.rgbGreen) and
             (PA^.rgbBlue = PB^.rgbBlue) then
            PA^.rgbReserved := 255
          else
            PCardinal(PA)^ := 0;
          Inc(PA); Inc(PB);
        end;
      end;
    finally
      OnWhite.Free;
    end;
  except
    Result.Free;
    raise;
  end;
end;

procedure TCWSEdit.DrawIcon(G: TGPGraphics; Rect: TGPRectF; Style: TCWSEditButtonStyle);
var
  Pen: TGPPen;
  Brush: TGPSolidBrush;
  IconR: TGPRectF;
  GPBmp: TGPBitmap;
  FinalMargin: Single;
  TempBmp: TBitmap;
  TargetSize: Single;
begin
  Pen := TGPPen.Create(MakeGPColor(FButtonIconColor), ScaleF(1.2));
  Brush := TGPSolidBrush.Create(MakeGPColor(FButtonIconColor));
  try
    if FButtonIconSize > 0 then
    begin
      // Fixed icon size mode — value given in px at design-time,
      // scaled with DPI, icon centered inside the button area.
      // Clamping to the button size prevents the icon from "sticking out"
      // even for very large values.
      TargetSize := Scale(FButtonIconSize);
      if TargetSize > Rect.Width then
        TargetSize := Rect.Width;
      if TargetSize > Rect.Height then
        TargetSize := Rect.Height;

      IconR.X := Rect.X + (Rect.Width - TargetSize) / 2;
      IconR.Y := Rect.Y + (Rect.Height - TargetSize) / 2;
      IconR.Width := TargetSize;
      IconR.Height := TargetSize;
    end
    else
    begin
      // Default mode (behavior from before ButtonIconSize was added) —
      // icon fills the button minus margin. Round prevents
      // the icon from "floating" between pixels and looking blurry.
      FinalMargin := Round(ScaleF(7.0));
      if Style = ebsClear then
        FinalMargin := FinalMargin + ScaleF(0.5);

      IconR := Rect;
      IconR.X := IconR.X + FinalMargin;
      IconR.Y := IconR.Y + FinalMargin;
      IconR.Width := IconR.Width - (FinalMargin * 2);
      IconR.Height := IconR.Height - (FinalMargin * 2);
    end;

    G.SetSmoothingMode(SmoothingModeAntiAlias);
    G.SetInterpolationMode(InterpolationModeHighQualityBicubic);

    case Style of
      ebsClear:
        begin
          G.DrawLine(Pen, IconR.X, IconR.Y, IconR.X + IconR.Width, IconR.Y + IconR.Height);
          G.DrawLine(Pen, IconR.X + IconR.Width, IconR.Y, IconR.X, IconR.Y + IconR.Height);
        end;

      ebsSearch:
        begin
          G.DrawEllipse(Pen, IconR.X, IconR.Y, IconR.Width * 0.7, IconR.Height * 0.7);
          G.DrawLine(Pen, IconR.X + IconR.Width * 0.6, IconR.Y + IconR.Height * 0.6,
            IconR.X + IconR.Width, IconR.Y + IconR.Height);
        end;

      ebsPassword:
        begin
          G.DrawEllipse(Pen, IconR.X, IconR.Y + IconR.Height * 0.2, IconR.Width, IconR.Height * 0.6);
          G.FillEllipse(Brush, IconR.X + IconR.Width * 0.35, IconR.Y + IconR.Height * 0.35,
            IconR.Width * 0.3, IconR.Height * 0.3);
          if (FEdit <> nil) and (FEdit.PasswordChar <> #0) then
            G.DrawLine(Pen, IconR.X + IconR.Width, IconR.Y + IconR.Height * 0.2,
              IconR.X, IconR.Y + IconR.Height * 0.8);
        end;

      ebsCustom:
        begin
          if Assigned(FImages) and (FImageIndex >= 0) and (FImageIndex < FImages.Count)
             and (FImages.Width > 0) and (FImages.Height > 0) then
          begin
            TempBmp := RenderImageListGlyph(FImages, FImageIndex);
            try
              GPBmp := TGPBitmap.Create(TempBmp.Width, TempBmp.Height,
                -TempBmp.Width * 4, PixelFormat32bppPARGB,
                TempBmp.ScanLine[0]);
              try
                if GPBmp.GetLastStatus = Ok then
                  G.DrawImage(GPBmp, IconR.X, IconR.Y, IconR.Width, IconR.Height);
              finally
                GPBmp.Free;
              end;
            finally
              TempBmp.Free;
            end;
          end
          else if Assigned(FButtonIcon) and Assigned(FButtonIcon.Graphic)
            and (not FButtonIcon.Graphic.Empty) then
          begin
            GPBmp := TGPBitmap.Create(FButtonIcon.Bitmap.Handle, 0);
            try
              if GPBmp.GetLastStatus = Ok then
                G.DrawImage(GPBmp, IconR.X, IconR.Y, IconR.Width, IconR.Height);
            finally
              GPBmp.Free;
            end;
          end;
        end;
    end;
  finally
    Pen.Free;
    Brush.Free;
  end;
end;

procedure TCWSEdit.PaintToBuffer;
var
  G: TGPGraphics;
  Path: TGPGraphicsPath;
  Brush: TGPSolidBrush;
  Pen: TGPPen;
  W, H, R: Single;
  FontFamily: TGPFontFamily;
  GPFont: TGPFont;
  TextBrush: TGPSolidBrush;
  LblColor: TColor;
  BtnR: TRect;
  BtnPath: TGPGraphicsPath;
begin
  EnsureBuffer;
  W := Width;
  H := Height;
  R := ScaleF(FCornerRadius);
  FBuffer.Canvas.Brush.Color := GetParentBgColor;
  FBuffer.Canvas.FillRect(Rect(0, 0, Width, Height));
  DrawParentBackground(FBuffer.Canvas.Handle, R);
  G := TGPGraphics.Create(FBuffer.Canvas.Handle);
  try
    G.SetSmoothingMode(SmoothingModeAntiAlias);
    G.SetPixelOffsetMode(PixelOffsetModeHalf);
    Path := CreateRoundRectPath(0.5, 0.5, W - 1, H - 1, R);
    try
      Brush := TGPSolidBrush.Create(MakeGPColor(GetCurrentBgColor));
      try
        G.FillPath(Brush, Path);
      finally Brush.Free;
      end;
      Pen := TGPPen.Create(MakeGPColor(GetCurrentBorderColor), 1.0);
      try
        G.DrawPath(Pen, Path);
      finally Pen.Free;
      end;
    finally Path.Free;
    end;

    if FButtonStyle <> ebsNone then
    begin
      BtnR := GetButtonRect;
      if FButtonPressed and FButtonHovered then
      begin
        BtnPath := CreateRoundRectPath(BtnR.Left, BtnR.Top, BtnR.Width, BtnR.Height, R);
        Brush := TGPSolidBrush.Create(MakeGPColor(FButtonPressedColor));
        try
          G.FillPath(Brush, BtnPath);
        finally Brush.Free;
          BtnPath.Free;
        end;
      end
      else if FButtonHovered then
      begin
        BtnPath := CreateRoundRectPath(BtnR.Left, BtnR.Top, BtnR.Width, BtnR.Height, R);
        Brush := TGPSolidBrush.Create(MakeGPColor(FButtonHoverColor));
        try
          G.FillPath(Brush, BtnPath);
        finally Brush.Free;
          BtnPath.Free;
        end;
      end;
      // First draw the GDI+ button background, then call DrawIcon
      DrawIcon(G, MakeRect(Single(BtnR.Left), Single(BtnR.Top), Single(BtnR.Width), Single(BtnR.Height)), FButtonStyle);
    end;

    if FFocused and Enabled then
    begin
      Path := CreateRoundRectPath(0.0, 0.0, W, H, R);
      try
        G.SetClip(Path);
      finally Path.Free;
      end;
      G.SetSmoothingMode(SmoothingModeNone);
      Brush := TGPSolidBrush.Create(MakeGPColor(FAccentColor));
      try
        G.FillRectangle(Brush, 0, Height - Scale(2), Width, Scale(2));
      finally Brush.Free;
      end;
      G.ResetClip;
    end;

    if FLabel <> '' then
    begin
      G.SetTextRenderingHint(TextRenderingHintClearTypeGridFit);
      FontFamily := TGPFontFamily.Create('Segoe UI');
      try
        GPFont := TGPFont.Create(FontFamily, ScaleF(9), FontStyleRegular, UnitPixel);
        try
          if FFocused then
            LblColor := FAccentColor
          else
            LblColor := FLabelColor;
          TextBrush := TGPSolidBrush.Create(MakeGPColor(LblColor));
          try
            G.DrawString(FLabel, -1, GPFont, MakePoint(R + ScaleF(6), ScaleF(5)), TextBrush);
          finally
            TextBrush.Free;
          end;
        finally
          GPFont.Free;
        end;
      finally
        FontFamily.Free;
      end;
    end;
  finally
    G.Free;
  end;
end;

procedure TCWSEdit.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited;
  if (Operation = opRemove) and (AComponent = FImages) then
    FImages := nil;
end;

procedure TCWSEdit.UpdateEditPosition;
var
  L, T, R, B, Margin, RightMargin: Integer;
  InnerLeftMargin: Integer;
begin
  if (FEdit = nil) or (FEdit.Font = nil) then
    Exit;
  // WinUI 3 TextBox: the first glyph's ink starts 11 px from the outer
  // edge (1 px border + 10 px padding) at the default CornerRadius of 4.
  Margin := Scale(6) + Round(ScaleF(FCornerRadius));
  L := Margin;
  if FButtonStyle <> ebsNone then
    RightMargin := Width - GetButtonRect.Left + Scale(2)
  else
    RightMargin := Margin;
  R := Width - RightMargin;

  // With taCenter and a visible button: FEdit stays in its original
  // geometry (from the left edge to the button), but we shift the text
  // centering point to the right by the inner LEFT margin of the edit.
  // Value = RightMargin - Margin (~ button width) makes
  // Windows center the text exactly in the middle of the WHOLE component.
  // Without the button: InnerLeftMargin = 0 (RightMargin = Margin).
  InnerLeftMargin := 0;
  if (FAlignment = taCenter) and (FButtonStyle <> ebsNone) then
    InnerLeftMargin := RightMargin - Margin;

  // Save the margin BEFORE SetBounds, so that WMSize (triggered by
  // SetBounds) applies the correct value immediately. The second
  // ApplyInnerMargins at the end is for safety (belt-and-suspenders).
  FEdit.FInnerLeftMargin := InnerLeftMargin;

  Canvas.Font.Assign(Font);
  if FLabel <> '' then
    T := Scale(18) + Scale(6)
  else
  begin
    // Centre the text itself, not its line box (CentredTextTop). TextHeight
    // runs first so the canvas already has the font selected.
    B := Canvas.TextHeight('Ag');
    T := CentredTextTop(Canvas.Handle, Height, B);
  end;
  B := T + Canvas.TextHeight('Ag');
  if R <= L then
    R := L + 1;
  if B <= T then
    B := T + 1;
  FEdit.SetBounds(L, T, R - L, B - T);
  FEdit.ApplyInnerMargins;
end;

procedure TCWSEdit.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  IsOverBtn: Boolean;
begin
  inherited;
  if FButtonStyle <> ebsNone then
  begin
    IsOverBtn := PtInRect(GetButtonRect, Point(X, Y));
    if FButtonHovered <> IsOverBtn then
    begin
      FButtonHovered := IsOverBtn;
      Invalidate;
      if FButtonHovered then
        Cursor := crArrow
      else
        Cursor := crIBeam;
    end;
  end;
end;

procedure TCWSEdit.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and FButtonHovered then
  begin
    { Show the pressed state now and fire the action on release (the usual
      button behaviour), so ButtonPressedColor is actually visible. Capture the
      mouse so we still receive MouseUp if the cursor drifts off the button. }
    FButtonPressed := True;
    MouseCapture := True;
    { ebsPassword works like the WinUI 3 reveal button: the text is visible only
      while the button is held down and gets masked again on release. }
    SetPasswordReveal(True);
    Invalidate;
    Exit;
  end;
  inherited;
  { Pass focus to the inner edit after a click on the frame, padding or label.
    A plain SetFocus, so AutoSelect selects the text like on Tab-in. }
  if (Button = mbLeft) and (FEdit <> nil) and FEdit.CanFocus then
    FEdit.SetFocus;
end;

procedure TCWSEdit.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  WasPressed: Boolean;
begin
  WasPressed := FButtonPressed;
  if FButtonPressed then
  begin
    FButtonPressed := False;
    MouseCapture := False;
    { Mask again on release — also when the release lands outside the button }
    SetPasswordReveal(False);
    { Keep the hover state in sync now that capture is released }
    FButtonHovered := PtInRect(GetButtonRect, Point(X, Y));
    Invalidate;
  end;
  inherited;
  { Fire only on a release that lands back on the button — a release dragged
    off the button cancels the click, like a standard push button. }
  if WasPressed and (Button = mbLeft) and PtInRect(GetButtonRect, Point(X, Y)) then
    HandleButtonClick;
  Invalidate;
end;

// WM_LBUTTONDOWN handling as backup — when the click lands directly on the window
// (e.g. padding, label, border area) and isn't intercepted by MouseDown
procedure TCWSEdit.WMLButtonDown(var Msg: TWMLButtonDown);
begin
  inherited;
  { NOT for a click on the button: MouseDown (dispatched by the inherited call
    above) has already started the ebsPassword reveal, and focusing the edit from
    here would run TCustomEdit's AutoSelect and select the whole password —
    exactly the selection the reveal button must not make. The button returns the
    focus itself, caret-preserving, in HandleButtonClick. }
  if (FButtonStyle <> ebsNone) and
     PtInRect(GetButtonRect, Point(Msg.XPos, Msg.YPos)) then
    Exit;
  if (FEdit <> nil) and FEdit.CanFocus and not FEdit.Focused then
    FEdit.SetFocus;
end;

// Capture can be cancelled without a MouseUp (modal dialog, Alt+Tab, ESC).
// Without this the revealed password would stay visible.
procedure TCWSEdit.WMCancelMode(var Msg: TMessage);
begin
  inherited;
  if FButtonPressed then
  begin
    FButtonPressed := False;
    SetPasswordReveal(False);
    Invalidate;
  end;
end;

procedure TCWSEdit.SetButtonStyle(const Value: TCWSEditButtonStyle);
begin
  if FButtonStyle <> Value then
  begin
    FButtonStyle := Value;
    UpdateEditPosition;
    Invalidate;
  end;
end;

procedure TCWSEdit.SetButtonIconColor(const Value: TColor);
begin
  if FButtonIconColor <> Value then
  begin
    FButtonIconColor := Value;
    Invalidate;
  end;
end;

procedure TCWSEdit.SetButtonHoverColor(const Value: TColor);
begin
  if FButtonHoverColor <> Value then
  begin
    FButtonHoverColor := Value;
    Invalidate;
  end;
end;

procedure TCWSEdit.SetButtonPressedColor(const Value: TColor);
begin
  if FButtonPressedColor <> Value then
  begin
    FButtonPressedColor := Value;
    Invalidate;
  end;
end;

procedure TCWSEdit.SetButtonIcon(const Value: TPicture);
begin
  FButtonIcon.Assign(Value);
end;

procedure TCWSEdit.SetButtonIconSize(const Value: Integer);
var
  NewVal: Integer;
begin
  // Negative values make no sense - clamp to 0 (= auto mode).
  NewVal := Value;
  if NewVal < 0 then
    NewVal := 0;
  if FButtonIconSize <> NewVal then
  begin
    FButtonIconSize := NewVal;
    if FButtonStyle <> ebsNone then
      Invalidate;
  end;
end;

procedure TCWSEdit.SetImages(const Value: TCustomImageList);
begin
  if FImages <> Value then
  begin
    FImages := Value;
    if FImages <> nil then
      FImages.FreeNotification(Self);
    Invalidate;
  end;
end;

procedure TCWSEdit.SetImageIndex(const Value: TImageIndex);
begin
  if FImageIndex <> Value then
  begin
    FImageIndex := Value;
    Invalidate;
  end;
end;

procedure TCWSEdit.ButtonIconChanged(Sender: TObject);
begin
  Invalidate;
end;

procedure TCWSEdit.SkipExplicitFont(Reader: TReader);
begin
  Reader.ReadBoolean;
end;

procedure TCWSEdit.DefineProperties(Filer: TFiler);
begin
  inherited;
  { 1.9.19 could write a hidden ExplicitFont flag; it is no longer used, but
    DFMs saved by that version must still load — read and drop it, never write. }
  Filer.DefineProperty('ExplicitFont', SkipExplicitFont, nil, False);
end;

procedure TCWSEdit.SetName(const Value: TComponentName);
var
  ChangeText: Boolean;
begin
  { Same rule as TControl.SetName for a TEdit (csSetCaption): while the text
    still equals the name - e.g. a freshly dropped control - renaming it renames
    the text too. TControl.SetName only updates the window text of this wrapper,
    not the Text property published here, so do it ourselves. }
  ChangeText := not (csLoading in ComponentState) and (Name = Text) and
    ((Owner = nil) or not (Owner is TControl) or
     not (csLoading in TControl(Owner).ComponentState));
  inherited SetName(Value);
  if ChangeText then
    Text := Value;
end;

procedure TCWSEdit.SetLabelColor(const Value: TColor);
begin
  if FLabelColor <> Value then
  begin
    FLabelColor := Value;
    Invalidate;
  end;
end;

procedure TCWSEdit.SyncEditFont;
begin
  if FEdit = nil then
    Exit;
  FEdit.Font.Assign(Font);
  AdjustHeight;
  UpdateEditPosition;
  Invalidate;
end;

procedure TCWSEdit.Loaded;
begin
  inherited;
  SyncEditFont;
end;

procedure TCWSEdit.EditEnter(Sender: TObject);
begin
  FFocused := True;
  ApplyStateChange;
  if FAutoSelect and not FReadOnly then
    PostMessage(FEdit.Handle, EM_SETSEL, 0, -1);
  { PopupMenu shortcuts fire without the menu ever being shown, so its
    PopupComponent must point at the focused control, not the last one
    right-clicked (or nil). }
  if Assigned(PopupMenu) then
    PopupMenu.PopupComponent := Self;
  if Assigned(FOnEnter) then
    FOnEnter(Self);
end;

procedure TCWSEdit.EditExit(Sender: TObject);
begin
  FFocused := False;
  ApplyStateChange;
  if Assigned(FOnExit) then
    FOnExit(Self);
end;

procedure TCWSEdit.EditChange(Sender: TObject);
begin
  FText := FEdit.Text;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TCWSEdit.EditKeyPress(Sender: TObject; var Key: Char);
begin
  if Assigned(FOnKeyPress) then
    FOnKeyPress(Self, Key);
end;

procedure TCWSEdit.EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Assigned(FOnKeyDown) then
    FOnKeyDown(Self, Key, Shift);
end;

procedure TCWSEdit.EditKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Assigned(FOnKeyUp) then
    FOnKeyUp(Self, Key, Shift);
end;

procedure TCWSEdit.EditClick(Sender: TObject);
begin
  if Assigned(FOnClick) then
    FOnClick(Self);
end;

procedure TCWSEdit.EditDblClick(Sender: TObject);
begin
  if Assigned(FOnDblClick) then
    FOnDblClick(Self);
end;

procedure TCWSEdit.EditMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Assigned(FOnMouseDown) then
    FOnMouseDown(Self, Button, Shift, X, Y);
end;

procedure TCWSEdit.EditMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Assigned(FOnMouseUp) then
    FOnMouseUp(Self, Button, Shift, X, Y);
end;

procedure TCWSEdit.EditMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if Assigned(FOnMouseMove) then
    FOnMouseMove(Self, Shift, X, Y);
end;

procedure TCWSEdit.EditContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
var
  ScreenPos: TPoint;
begin
  if Assigned(FOnContextPopup) then
    FOnContextPopup(Self, MousePos, Handled);
  if not Handled and Assigned(PopupMenu) then
  begin
    ScreenPos := FEdit.ClientToScreen(MousePos);
    PopupMenu.PopupComponent := Self;
    PopupMenu.Popup(ScreenPos.X, ScreenPos.Y);
    Handled := True;
  end;
end;

function TCWSEdit.Scale(Value: Integer): Integer;
begin
  Result := MulDiv(Value, CurrentPPI, 96);
end;

function TCWSEdit.ScaleF(Value: Single): Single;
begin
  Result := Value * CurrentPPI / 96;
end;

function TCWSEdit.MakeGPColor(AColor: TColor; Alpha: Byte): Cardinal;
var
  C: TColor;
begin
  C := ColorToRGB(AColor);
  Result := Winapi.GDIPAPI.MakeColor(Alpha, GetRValue(C), GetGValue(C), GetBValue(C));
end;

function TCWSEdit.CreateRoundRectPath(X, Y, W, H, R: Single): TGPGraphicsPath;
var
  D: Single;
begin
  Result := TGPGraphicsPath.Create;
  D := R * 2;
  if D > H then
    D := H;
  if D > W then
    D := W;
  Result.AddArc(X, Y, D, D, 180, 90);
  Result.AddArc(X + W - D, Y, D, D, 270, 90);
  Result.AddArc(X + W - D, Y + H - D, D, D, 0, 90);
  Result.AddArc(X, Y + H - D, D, D, 90, 90);
  Result.CloseFigure;
end;

function TCWSEdit.GetParentBgColor: TColor;
begin
  if Parent <> nil then
    Result := TControlAccess(Parent).Color
  else
    Result := clBtnFace;
end;

procedure TCWSEdit.DrawParentBackground(DC: HDC; ARadius: Single);
var
  SaveIdx: Integer;
  D: Integer;
begin
  { The GetParentBgColor fill done by the caller is only a correct guess when the
    parent paints itself as a flat fill of that very color. A container drawing a
    gradient/card background, a VCL-styled form, or a parent whose Color is out
    of sync with what it actually paints all leave visible wrong-colored
    triangles outside our rounded corners — so let the parent render its real
    background here instead.
    Done at design time too: the corners are transparent, so they show what the
    parent really paints there — a TCWSShadow under the control, and the
    designer dot grid of a form. }
  if Parent = nil then
    Exit;
  SaveIdx := SaveDC(DC);
  try
    { Clip to the sliver outside the rounded body (inset 2 px, concentric, so the whole
      antialiased edge blends against real parent pixels). Keeps the parent's
      paint cheap — it is repeated on every hover/focus repaint. A clip path
      is in logical units (a region would be in device units and miss the corners
      in a double-buffered partial paint, whose memory DC is offset to the update
      rectangle); it must still be set before MoveWindowOrg. }
    D := Round(ARadius) * 2;
    if D < 4 then D := 4;
    BeginPath(DC);
    RoundRect(DC, 2, 2, Width - 1, Height - 1, D - 4, D - 4);
    EndPath(DC);
    SelectClipPath(DC, RGN_DIFF);
    { Shift the origin so the parent paints in its own coordinate system. }
    MoveWindowOrg(DC, -Left, -Top);
    Parent.Perform(WM_ERASEBKGND, WPARAM(DC), 0);
    { Parents that swallow WM_ERASEBKGND and paint in WM_PAINT (all the CWStudio
      containers do) only respond to this one. }
    Parent.Perform(WM_PRINTCLIENT, WPARAM(DC), PRF_CLIENT);
  finally
    RestoreDC(DC, SaveIdx);
  end;
end;

procedure TCWSEdit.EnsureBuffer;
begin
  if (FBuffer.Width <> Width) or (FBuffer.Height <> Height) then
    FBuffer.SetSize(Width, Height);
end;

procedure TCWSEdit.WMEraseBkgnd(var Msg: TWMEraseBkgnd);
begin
  Msg.Result := 1;
end;

function TCWSEdit.GetCurrentBgColor: TColor;
begin
  if not Enabled then
    Result := FDisabledColor
  else if FFocused then
    Result := FBackgroundFocusColor
  else if FHovered then
    Result := FBackgroundHoverColor
  else
    Result := FBackgroundColor;
end;

function TCWSEdit.GetCurrentBorderColor: TColor;
begin
  if not Enabled then
    Result := FDisabledBorderColor
  else
    Result := FBorderColor;
end;

function TCWSEdit.Focused: Boolean;
begin
  Result := inherited Focused or ((FEdit <> nil) and FEdit.Focused);
end;

procedure TCWSEdit.ApplyStateChange;
var
  C: TColor;
  FullRgn, EditRgn: HRGN;
begin
  if FEdit = nil then
    Exit;
  C := GetCurrentBgColor;
  if FEdit.Color <> C then
  begin
    FEdit.Color := C;
    if FEdit.HandleAllocated then
      FEdit.Invalidate;
  end;
  if HandleAllocated then
  begin
    FullRgn := CreateRectRgn(0, 0, Width, Height);
    EditRgn := CreateRectRgn(FEdit.Left, FEdit.Top, FEdit.Left + FEdit.Width, FEdit.Top + FEdit.Height);
    CombineRgn(FullRgn, FullRgn, EditRgn, RGN_DIFF);
    InvalidateRgn(Handle, FullRgn, False);
    DeleteObject(EditRgn);
    DeleteObject(FullRgn);
  end
  else
    Invalidate;
end;

procedure TCWSEdit.AdjustHeight;
var
  NewH: Integer;
begin
  if not FAutoSizeHeight or (FEdit = nil) then
    Exit;
  Canvas.Font.Assign(Font);
  if FLabel <> '' then
  begin
    NewH := Scale(18) + Canvas.TextHeight('Ag') + Scale(12);
    if NewH < Scale(28) then
      NewH := Scale(28);
  end
  else
    // WinUI 3 TextBox: 32 px (MinHeight), taller only for a large font.
    NewH := Max(Scale(32), Canvas.TextHeight('Ag') + Scale(12));
  if Height <> NewH then
    Height := NewH;
end;

procedure TCWSEdit.SetAutoSizeHeight(const Value: Boolean);
begin
  if FAutoSizeHeight <> Value then
  begin
    FAutoSizeHeight := Value;
    if FAutoSizeHeight then
      AdjustHeight;
  end;
end;

procedure TCWSEdit.CMFontChanged(var Msg: TMessage);
begin
  inherited;
  SyncEditFont;
end;

procedure TCWSEdit.CMParentFontChanged(var Msg: TMessage);
begin
  inherited;
  SyncEditFont;
end;

procedure TCWSEdit.WMPaint(var Msg: TWMPaint);
var
  PS: TPaintStruct;
  DC: HDC;
begin
  if Msg.DC <> 0 then
  begin
    inherited;
    Exit;
  end;
  DC := BeginPaint(Handle, PS);
  try
    PaintToBuffer;
    BitBlt(DC, 0, 0, Width, Height, FBuffer.Canvas.Handle, 0, 0, SRCCOPY);
  finally EndPaint(Handle, PS);
  end;
end;

procedure TCWSEdit.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := Params.Style or WS_CLIPCHILDREN;
end;

procedure TCWSEdit.Paint;
begin
  PaintToBuffer;
  BitBlt(Canvas.Handle, 0, 0, Width, Height, FBuffer.Canvas.Handle, 0, 0, SRCCOPY);
end;

procedure TCWSEdit.Resize;
begin
  inherited;
  UpdateEditPosition;
  Invalidate;
end;

procedure TCWSEdit.CreateWnd;
begin
  inherited;
  if FEdit <> nil then
  begin
    FEdit.Font.Assign(Font);
    AdjustHeight;
    UpdateEditPosition;
  end;
end;

procedure TCWSEdit.ChangeScale(M, D: Integer);
begin
  inherited ChangeScale(M, D);
  SyncEditFont;
end;

procedure TCWSEdit.SetFocus;
begin
  if FEdit.CanFocus then
    FEdit.SetFocus
  else
    inherited;
end;

procedure TCWSEdit.CMMouseEnter(var Msg: TMessage);
begin
  inherited;
  if not FHovered then
  begin
    FHovered := True;
    ApplyStateChange;
  end;
  if Assigned(FOnMouseEnter) then
    FOnMouseEnter(Self);
end;

procedure TCWSEdit.CMMouseLeave(var Msg: TMessage);
begin
  inherited;
  if FHovered then
  begin
    FHovered := False;
    ApplyStateChange;
  end;
  FButtonHovered := False;
  Invalidate;
  if Assigned(FOnMouseLeave) then
    FOnMouseLeave(Self);
end;

procedure TCWSEdit.CMEnabledChanged(var Msg: TMessage);
begin
  inherited;
  ApplyStateChange;
end;

procedure TCWSEdit.WMContextMenu(var Msg: TWMContextMenu);
var
  MousePos: TPoint;
  Handled: Boolean;
begin
  if Msg.XPos = -1 then
    MousePos := Point(-1, -1)
  else
    MousePos := ScreenToClient(Point(Msg.XPos, Msg.YPos));
  Handled := False;
  if Assigned(FOnContextPopup) then
    FOnContextPopup(Self, MousePos, Handled);
  if not Handled and Assigned(PopupMenu) then
  begin
    PopupMenu.PopupComponent := Self;
    if Msg.XPos = -1 then
    begin
      MousePos := ClientToScreen(Point(0, 0));
      PopupMenu.Popup(MousePos.X, MousePos.Y);
    end
    else
      PopupMenu.Popup(Msg.XPos, Msg.YPos);
  end
  else if not Handled and (FEdit <> nil) and FEdit.HandleAllocated then
    FEdit.Perform(WM_CONTEXTMENU, FEdit.Handle, MakeLParam(Word(Msg.XPos), Word(Msg.YPos)));
end;

function TCWSEdit.GetText: string;
begin
  if FEdit <> nil then
    Result := FEdit.Text
  else
    Result := FText;
end;

procedure TCWSEdit.SetText(const Value: string);
begin
  FText := Value;
  if FEdit <> nil then
    FEdit.Text := Value;
end;

procedure TCWSEdit.SetLabel(const Value: string);
begin
  if FLabel <> Value then
  begin
    FLabel := Value;
    AdjustHeight;
    UpdateEditPosition;
    Invalidate;
  end;
end;

procedure TCWSEdit.SetCornerRadius(const Value: Single);
begin
  if FCornerRadius <> Value then
  begin
    FCornerRadius := Max(0, Min(Value, 20));
    UpdateEditPosition;
    Invalidate;
  end;
end;

procedure TCWSEdit.SetAccentColor(const Value: TColor);
begin
  if FAccentColor <> Value then
  begin
    FAccentColor := Value;
    Invalidate;
  end;
end;

procedure TCWSEdit.SetBackgroundColor(const Value: TColor);
begin
  if FBackgroundColor <> Value then
  begin
    FBackgroundColor := Value;
    ApplyStateChange;
  end;
end;

procedure TCWSEdit.SetBackgroundFocusColor(const Value: TColor);
begin
  if FBackgroundFocusColor <> Value then
  begin
    FBackgroundFocusColor := Value;
    // Refresh now so a focused control adopts the new theme color
    // immediately, without waiting for a mouse-over to repaint.
    if FFocused then
      ApplyStateChange;
  end;
end;

procedure TCWSEdit.SetBackgroundHoverColor(const Value: TColor);
begin
  if FBackgroundHoverColor <> Value then
  begin
    FBackgroundHoverColor := Value;
    if FHovered and not FFocused then
      ApplyStateChange;
  end;
end;

procedure TCWSEdit.SetBorderColor(const Value: TColor);
begin
  if FBorderColor <> Value then
  begin
    FBorderColor := Value;
    Invalidate;
  end;
end;

procedure TCWSEdit.SetDisabledColor(const Value: TColor);
begin
  if FDisabledColor <> Value then
  begin
    FDisabledColor := Value;
    if not Enabled then
      ApplyStateChange;
  end;
end;

procedure TCWSEdit.SetDisabledBorderColor(const Value: TColor);
begin
  if FDisabledBorderColor <> Value then
  begin
    FDisabledBorderColor := Value;
    if not Enabled then
      Invalidate;
  end;
end;

procedure TCWSEdit.SetReadOnly(const Value: Boolean);
begin
  FReadOnly := Value;
  if FEdit <> nil then
    FEdit.ReadOnly := Value;
end;

procedure TCWSEdit.SetPasswordChar(const Value: Char);
begin
  FPasswordChar := Value;
  if FEdit <> nil then
  begin
    FEdit.PasswordChar := Value;
    FEdit.Font.Assign(Font);
    UpdateEditPosition;
    Invalidate;
  end;
end;

procedure TCWSEdit.SetMaxLength(const Value: Integer);
begin
  FMaxLength := Value;
  if FEdit <> nil then
    FEdit.MaxLength := Value;
end;

procedure TCWSEdit.SetAutoSelect(const Value: Boolean);
begin
  FAutoSelect := Value;
  if FEdit <> nil then
    FEdit.AutoSelect := Value;
end;

procedure TCWSEdit.SetTextHint(const Value: string);
begin
  FTextHint := Value;
  if FEdit <> nil then
    FEdit.TextHint := Value;
end;

procedure TCWSEdit.SetNumbersOnly(const Value: Boolean);
begin
  FNumbersOnly := Value;
  if FEdit <> nil then
  begin
    FEdit.NumbersOnly := Value;
    FEdit.Font.Assign(Font);
    UpdateEditPosition;
    Invalidate;
  end;
end;

procedure TCWSEdit.SetCharCase(const Value: TEditCharCase);
begin
  FCharCase := Value;
  if FEdit <> nil then
  begin
    FEdit.CharCase := Value;
    FEdit.Font.Assign(Font);
    UpdateEditPosition;
    Invalidate;
  end;
end;

procedure TCWSEdit.SetHideSelection(const Value: Boolean);
begin
  FHideSelection := Value;
  if FEdit <> nil then
    FEdit.HideSelection := Value;
end;

procedure TCWSEdit.SetSelectionColor(const Value: TColor);
begin
  if FSelectionColor <> Value then
  begin
    FSelectionColor := Value;
    if FEdit <> nil then
    begin
      FEdit.FSelectionColor := Value;
      FEdit.FUseCustomSelection := (FSelectionColor <> clNone) or (FSelectionTextColor <> clNone);
      FEdit.Invalidate;
    end;
  end;
end;

procedure TCWSEdit.SetSelectionTextColor(const Value: TColor);
begin
  if FSelectionTextColor <> Value then
  begin
    FSelectionTextColor := Value;
    if FEdit <> nil then
    begin
      FEdit.FSelectionTextColor := Value;
      FEdit.FUseCustomSelection := (FSelectionColor <> clNone) or (FSelectionTextColor <> clNone);
      FEdit.Invalidate;
    end;
  end;
end;

procedure TCWSEdit.SetAlignment(const Value: TAlignment);
begin
  if FAlignment <> Value then
  begin
    FAlignment := Value;
    if FEdit <> nil then
      FEdit.Alignment := Value;
    UpdateEditPosition;
    Invalidate;
  end;
end;

procedure TCWSEdit.SetEnabled(Value: Boolean);
begin
  inherited SetEnabled(Value);
  if FEdit <> nil then
    FEdit.Enabled := Value;
  ApplyStateChange;
end;

function TCWSEdit.GetSelStart: Integer;
begin
  if FEdit <> nil then
    Result := FEdit.SelStart
  else
    Result := 0;
end;

procedure TCWSEdit.SetSelStart(const Value: Integer);
begin
  if FEdit <> nil then
    FEdit.SelStart := Value;
end;

function TCWSEdit.GetSelLength: Integer;
begin
  if FEdit <> nil then
    Result := FEdit.SelLength
  else
    Result := 0;
end;

procedure TCWSEdit.SetSelLength(const Value: Integer);
begin
  if FEdit <> nil then
    FEdit.SelLength := Value;
end;

function TCWSEdit.GetSelText: string;
begin
  if FEdit <> nil then
    Result := FEdit.SelText
  else
    Result := '';
end;

procedure TCWSEdit.SetSelText(const Value: string);
begin
  if FEdit <> nil then
    FEdit.SelText := Value;
end;

procedure TCWSEdit.Clear;
begin
  if FEdit <> nil then
    FEdit.Clear;
end;

procedure TCWSEdit.ClearSelection;
begin
  if FEdit <> nil then
    FEdit.ClearSelection;
end;

procedure TCWSEdit.CopyToClipboard;
begin
  if FEdit <> nil then
    FEdit.CopyToClipboard;
end;

procedure TCWSEdit.CutToClipboard;
begin
  if FEdit <> nil then
    FEdit.CutToClipboard;
end;

procedure TCWSEdit.PasteFromClipboard;
begin
  if FEdit <> nil then
    FEdit.PasteFromClipboard;
end;

procedure TCWSEdit.SelectAll;
begin
  if FEdit <> nil then
    FEdit.SelectAll;
end;

procedure TCWSEdit.Undo;
begin
  if FEdit <> nil then
    FEdit.Undo;
end;

end.

