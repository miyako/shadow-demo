// Shadow Lab — form method (On Load / On Unload / On Timer)
#DECLARE()

var $index : Integer

Case of 
	: (FORM Event.code=On Load)
		ShadowDemo_Load()
		
	: (FORM Event.code=On Unload)
		SET TIMER(0)
		
	: (FORM Event.code=On Timer)
		If (Form.tourOn)
			$index:=(Form.tourIndex+1)%6
			Form.tourIndex:=$index
			ShadowDemo_ApplyAt($index)
		Else 
			If (Form.galleryPending)
				Form.galleryPending:=False
				SET TIMER(0)
				ShadowDemo_Gallery()
			End if 
		End if 
End case 
