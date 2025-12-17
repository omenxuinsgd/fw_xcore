--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()

function getSceneConfigaction(url,context)
	json_table = JSON:decode(context)
	i18n.setLocale(json_table.lang or 'zh-cn')
   local result = cpp.sql_select("select * from SceneConfig where id = " .. json_table.id .. ";")
   local res = JSON:decode(result)["data"] or {}
   return i18n.response(200, i18n.t('Suc'), res)
end