B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Private AC_WordChallengeInput1 As AC_WordChallengeInput
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
Root = Root1
	'load the layout to Root
Root.LoadLayout("choice") 
AC_WordChallengeInput1.SetChallenge("Bandeira")
End Sub
' Captura a resposta
Sub AC_WordChallengeInput1_OptionSelected (Value As String, IsCorrect As Boolean)
    If IsCorrect Then
        Log("Parabéns! Identificou o símbolo: " & Value)
        ' Chamar efeitos de vitória aqui
    Else
        Log("Errado! Tente novamente.")
        ' Chamar efeito Shake ou Defeat
    End If
End Sub




'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Private Sub AC_WordChallengeInput1_Finished (FullWord As String, Success As Boolean)
	
End Sub