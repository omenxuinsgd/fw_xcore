--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
function updatePlaceEnableaction(url,context)
	json_table = JSON:decode(context)
	i18n.setLocale(json_table.lang)
   --返回的是字符串
  sqltxt = string.format("update Place set enable=%d where chn = %d;", json_table.enable, json_table.chn)
  ret=cpp.sql_noselect(sqltxt)
  jsonstr={}
  if(ret==1) then
    jsonstr["status"]=200
    jsonstr["msg"]= i18n.t("UpdateSuc")
  else
    jsonstr["status"]=201
    jsonstr["msg"]= i18n.t("UpdateFail")
  end
	cpp.place_chage()
	--返回必须是字符串
	return JSON:encode(jsonstr)
end