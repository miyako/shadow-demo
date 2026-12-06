// Swaps the stage between the composite and the shadow layer.
// No CLI call: the component already returned both pictures.
If (Form.shadowOnly)
	If (Value type(Form.shadowPicture)=Is picture)
		Form.stagePicture:=Form.shadowPicture
	End if 
Else 
	If (Value type(Form.resultPicture)=Is picture)
		Form.stagePicture:=Form.resultPicture
	End if 
End if 
