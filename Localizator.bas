B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=6
@EndOfDesignText@
'version 1.01
Sub Class_Globals
	Private sql As SQL	
	Private Locale As String
	Private strings As Map
	Private fallback As Map 'textos em pt usados quando falta a traducao
	Private Const FALLBACK_LANG As String = "pt"
End Sub
'Initializes the object.
'Dir / FileName - Path to the database file
Public Sub Initialize (Dir As String, FileName As String)
	Dim folder As String
	If Dir = File.DirAssets Then
#if B4A
		folder = File.DirInternal
#else if B4I
		folder = File.DirLibrary
#else if B4J
		folder = File.DirTemp
#end if
		File.Copy(Dir, FileName, folder, "strings.db")
	Else
		folder = Dir
	End If
#if B4J
	sql.InitializeSQLite(folder, "strings.db", False)
#else
	sql.Initialize(folder, "strings.db", False)
#end if
	strings.Initialize
	fallback.Initialize
	LoadFallback
	Locale = FindLocale
	If sql.ExecQuerySingleResult2("SELECT count(*) FROM data WHERE lang = ?", Array As String(Locale)) = 0 Then
		Log($"Locale not found: ${Locale}. Switching to 'en'."$)
		Locale = "en"
	End If
	Log($"Device locale: ${Locale}"$)
	LoadStrings
End Sub

'Forces the localizator to use a specific language (two letters code)
Public Sub ForceLocale(Language As String)
	If Language = "" Or Language = Null Then Language = FALLBACK_LANG
	Language = Language.ToLowerCase
	If Language = Locale And strings.Size > 0 Then Return 'evita recarregar a BD sem necessidade
	Locale = Language
	LoadStrings
End Sub

Private Sub LoadFallback
	fallback.Clear
	Dim rs As ResultSet = sql.ExecQuery2("SELECT key, value FROM data WHERE lang = ?", Array As String(FALLBACK_LANG))
	Do While rs.NextRow
		fallback.Put(rs.GetString2(0), rs.GetString2(1))
	Loop
	rs.Close
End Sub

'True se a chave existe na lingua actual (sem usar o fallback).
Public Sub HasKey(Key As String) As Boolean
	If Key = Null Then Return False
	Return strings.ContainsKey(Key.ToLowerCase)
End Sub

Private Sub LoadStrings
	strings.Clear
	Dim rs As ResultSet = sql.ExecQuery2("SELECT key, value FROM data WHERE lang = ?", Array As String(Locale))
	Do While rs.NextRow
		strings.Put(rs.GetString2(0), rs.GetString2(1))
	Loop
	rs.Close
'	Log($"Found ${strings.Size} strings."$)
End Sub

'Localizes the items from the list and returns a new list.
Public Sub LocalizeList(Items As List) As List
	Dim res As List
	res.Initialize
	For Each s As String In Items
		res.Add(Localize(s))
	Next
	Return res
End Sub

'Localizes the given key.
'Ordem: lingua actual -> portugues (fallback) -> a propria chave.
'Note that the key matching is case insensitive.
Public Sub Localize(Key As String) As String
	If Key = Null Then Return ""
	Dim k As String = Key.ToLowerCase
	If strings.ContainsKey(k) Then Return strings.Get(k)
	If fallback.ContainsKey(k) Then Return fallback.Get(k)
	Return Key
End Sub

'Localizes a key with one or more parameters. The parameters need to be defined in the values.
Public Sub LocalizeParams(key As String, Params As List) As String
	Dim value As String = Localize(key)
	For i = 0 To Params.Size - 1
		value = value.Replace("{" & (i + 1) & "}", Params.Get(i))
	Next
	Return value
End Sub

#if B4A
Public Sub LocalizeLayout(PanelOrActivity As Panel) 
	ForceLocale(Starter.kvs.GetDefault("lang", FALLBACK_LANG))
	For Each v As View In PanelOrActivity.GetAllViewsRecursive 
		Dim tagKey As String = TagAsKey(v.Tag)
		If tagKey = "" Then Continue
		If v Is EditText Then  
			Dim et As EditText = v
			et.Hint = Localize(tagKey)
		Else If v Is Label Then
			Dim lbl As Label = v
			lbl.Text = Localize(tagKey)
		End If
	Next
End Sub

'Devolve a tag como chave de traducao, ou "" se nao for uma chave conhecida.
Private Sub TagAsKey(Tag As Object) As String
	If Tag = Null Or Not(Tag Is String) Then Return ""
	Dim k As String = Tag
	k = k.ToLowerCase
	If strings.ContainsKey(k) Or fallback.ContainsKey(k) Then Return k
	Return ""
End Sub
#else if B4I
Public Sub LocalizeLayout(Panel As Panel)
	For Each v As View In Panel.GetAllViewsRecursive
		If v Is Button Then
			Dim btn As Button = v
			btn.Text = Localize(btn.Text)	
		Else If v Is Label Then
			Dim lbl As Label = v
			lbl.Text = Localize(lbl.Text)
		Else If v Is TextField Then
			Dim tf As TextField = v
			tf.Text = Localize(tf.Text)
		Else if v Is TextView Then
			Dim tv As TextView = v
			tv.Text = Localize(tv.Text)
		End If
	Next
End Sub
#else if B4J
Public Sub LocalizeLayout(Pane As Pane)
	For Each n As Node In Pane.GetAllViewsRecursive
		If n Is TextArea Then
			Dim ta As TextArea = n
			ta.Text = Localize(ta.Text)
		Else If n Is TextField Then
			Dim tf As TextField = n
			tf.Text = Localize(tf.Text)
		Else if n Is Button Then
			Dim btn As Button = n
			btn.Text = Localize(btn.Text)
		Else if n Is CheckBox Then
			Dim cbx As CheckBox = n
			cbx.Text = Localize(cbx.Text)
		Else If n Is RadioButton Then
			Dim rbtn As RadioButton = n
			rbtn.Text = Localize(rbtn.Text)
		Else If n Is ToggleButton Then
			Dim tbtn As ToggleButton = n
			tbtn.Text = Localize(tbtn.Text)
		Else If n Is Label Then
			Dim lbl As Label = n
			lbl.Text = Localize(lbl.Text)
		End If
	Next
End Sub
#end If


Private Sub FindLocale As String
	#if B4A or B4J
		Dim jo As JavaObject
		jo = jo.InitializeStatic("java.util.Locale").RunMethod("getDefault", Null)
		Return jo.RunMethod("getLanguage", Null)
	#else if B4i
    Dim no As NativeObject
    Dim lang As String = no.Initialize("NSLocale") _
        .RunMethod("preferredLanguages", Null).RunMethod("objectAtIndex:", Array(0)).AsString
	If lang.Length > 2 Then lang = lang.SubString2(0, 2)
	Return lang
	#end if
End Sub

'Returns the current locale.
Public Sub getLanguage As String
	Return Locale
End Sub