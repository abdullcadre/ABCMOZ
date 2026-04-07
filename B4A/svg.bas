B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
'autor: @Abdullcadre (https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
'Date: 06/04/2026
'Version: 1.1.2
'Description: Optimized SVG interaction using WebViewExtras. Fixes stroke and fill issues.

#DesignerProperty: Key: DefaultSVGColor, DisplayName: Default SVG Color, FieldType: Color, DefaultValue: 0xFF2D5A27
#DesignerProperty: Key: HighlightColor, DisplayName: Highlight Color, FieldType: Color, DefaultValue: 0xFFFFD700

Sub Class_Globals
	Private mEventName As String 'ignore
	Private mCallBack As Object 'ignore
	Public mBase As B4XView
	Private xui As XUI
	Public Tag As Object
    
	Private wv As WebView
	Private wve As WebViewExtras
	Private blinkTimer As Timer
	Private isHighlighted As Boolean = False
	Private currentTarget As String = ""
    
	Private mDefaultColor As String
	Private mHighlightColor As String
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mEventName = EventName
	mCallBack = Callback
	blinkTimer.Initialize("Blink", 500)
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
    
	mDefaultColor = ColorToHex(xui.PaintOrColorToColor(Props.Get("DefaultSVGColor")))
	mHighlightColor = ColorToHex(xui.PaintOrColorToColor(Props.Get("HighlightColor")))
    
	wv.Initialize("wv")
	mBase.AddView(wv, 0, 0, mBase.Width, mBase.Height)
	wve.Initialize(wv)
	' Configuração WebViewExtras conforme documentação
	wve.addJavascriptInterface(wv, "B4A")
'	wve.addWebChromeClient(wv, "wve")
End Sub

Private Sub Base_Resize (Width As Double, Height As Double)
	wv.SetLayoutAnimated(0, 0, 0, Width, Height)
End Sub

Public Sub LoadSVGAsset(FileName As String)
	Dim svgContent As String = File.ReadString(File.DirAssets, FileName)
    
	' HTML com CSS para garantir que as linhas (stroke) e cores sejam manipuláveis
	Dim html As String = $"
        <html>
        <head>
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
                body { margin: 0; padding: 0; background: transparent; overflow: hidden; display: flex; justify-content: center; }
                svg { width: 100vw; height: 100vh; }
                path { transition: all 0.2s ease; cursor: pointer; fill: ${mDefaultColor}; stroke: #FFFFFF; stroke-width: 1px; }
            </style>
        </head>
        <body>
            ${svgContent}
            <script>
                // Função para mudar estilo forçadamente
                function setStyle(id, fill, stroke, width) {
                    var el = document.getElementById(id) || document.getElementsByName(id)[0] || document.querySelector('[title="' + id + '"]');
                    if (el) {
                        if (fill) el.style.setProperty('fill', fill, 'important');
                        if (stroke) el.style.setProperty('stroke', stroke, 'important');
                        if (width) el.style.setProperty('stroke-width', width, 'important');
                    }
                }

                // Configura os cliques em cada província
                document.querySelectorAll('path').forEach(el => {
                    el.onclick = function() {
                        var provinceId = this.id || this.getAttribute('name') || this.getAttribute('title');
                        // Chama o B4A através da interface definida no addJavascriptInterface
                        B4A.CallSub('${mEventName}_Click', true, provinceId);
                    };
                });
            </script>
        </body>
        </html>
    "$
	wv.LoadHtml(html)
End Sub

' Altera a cor de uma província para Amarelo (ou qualquer cor hex)
Public Sub SetProvinceColor(Id As String, ColorHex As String)
	wve.executeJavascript("setStyle('" & Id & "', '" & ColorHex & "', '', '')")
End Sub

' Altera as riscas (stroke) de uma província específica
Public Sub SetProvinceStroke(Id As String, StrokeColorHex As String, WidthPx As String)
	wve.executeJavascript("setStyle('" & Id & "', '', '" & StrokeColorHex & "', '" & WidthPx & "')")
End Sub

' Aplica amarelo para uma província
Public Sub SetToYellow(Id As String)
	SetProvinceColor(Id, "#FFFF00")
End Sub

' Inicia o efeito de piscar
Public Sub StartBlink(Id As String)
	currentTarget = Id
	blinkTimer.Enabled = True
End Sub

Public Sub StopBlink
	blinkTimer.Enabled = False
	SetProvinceColor(currentTarget, mDefaultColor)
	isHighlighted = False
End Sub

Private Sub Blink_Tick
	isHighlighted = Not(isHighlighted)
	Dim c As String = mDefaultColor
	If isHighlighted Then c = mHighlightColor
	SetProvinceColor(currentTarget, c)
End Sub

' Converte Int para Hex compatível com HTML/CSS
Private Sub ColorToHex(Clr As Int) As String
	Dim bc As ByteConverter
	Dim res As String = bc.HexFromBytes(bc.IntsToBytes(Array As Int(Clr)))
	Return "#" & res.SubString(2) ' Remove o Alpha (AA) e mantém RRGGBB
End Sub