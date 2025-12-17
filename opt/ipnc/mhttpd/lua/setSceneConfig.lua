--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()

function setSceneConfigaction(url,context)
	json_table = JSON:decode(context)
	i18n.setLocale(json_table.lang or 'zh-cn')
   local sql = string.format("update SceneConfig set config='%s' where id = %d;", JSON:encode(json_table.config), json_table.id)
   local res = cpp.sql_noselect(sql)
   print(res, '------------')
   if(res == 0) then
   	return i18n.response(400, i18n.t('Fail'))
   else
   	return i18n.response(200, i18n.t('Suc'))
   end
end