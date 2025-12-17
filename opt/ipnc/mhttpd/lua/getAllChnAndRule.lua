--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/getAllChnAndRule 就会执行到action
function getAllChnAndRuleaction(url,context)
	json_table = JSON:decode(context)
	i18n.setLocale(json_table.lang or 'zh-cn')
   local place = cpp.sql_select("select * from place;");
	 local rule = cpp.sql_select("select * from AlgRules;")
   
   json_place = JSON:decode(place)
	 json_rule = JSON:decode(rule)
   --返回必须是字符串
   return JSON:encode({
		 place=json_place["data"],
		 rule=json_rule["data"],
		 status=200,
		 message=i18n.t('Suc')
	 })
end