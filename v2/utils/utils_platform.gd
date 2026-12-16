## Detecta se está rodando no celular (para esconder dicas de teclado e usar gráficos leves).
class_name UtilsPlatform extends RefCounted


static func is_mobile() -> bool:
	return (
		OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
	)
