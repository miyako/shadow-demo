// ShadowDemo_Present
// Copies a render result into the form (called from a form context only).
#DECLARE($render : Object)

var $file : 4D.File
var $picture : Picture
var $texts : Object

$texts:=ShadowDemo_Describe($render)

$file:=Folder("/RESOURCES/demo").file(String($render.subject)+".png")
If ($file.exists)
	READ PICTURE FILE($file.platformPath; $picture)
	If (Value type($picture)=Is picture)
		Form.subjectPicture:=$picture
	End if 
End if 

If (Bool($render.ok))
	If (Form.shadowOnly && (Value type($render.shadowPicture)=Is picture))
		Form.stagePicture:=$render.shadowPicture
	Else 
		Form.stagePicture:=$render.picture
	End if 
	Form.shadowPicture:=$render.shadowPicture
Else 
	Form.stagePicture:=Form.subjectPicture
	Form.shadowPicture:=Null
End if 

Form.infoText:=$texts.info
Form.statusText:=$texts.status
