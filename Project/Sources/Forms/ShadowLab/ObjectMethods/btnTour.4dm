// On Clicked: start or stop the auto tour (On Timer advances the presets).
Form.tourOn:=Not(Bool(Form.tourOn))
If (Form.tourOn)
	SET TIMER(54)
	OBJECT SET TITLE(*; "btnTour"; "Stop tour")
Else 
	SET TIMER(0)
	OBJECT SET TITLE(*; "btnTour"; "Auto tour")
End if 
