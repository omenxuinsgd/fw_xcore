--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/updataplace 就会执行到updataplaceaction
function selectByChnaction(url,context)
   json_table=JSON:decode(context)
	 i18n.setLocale(json_table.lang)
	 if(json_table.chn == nil) then
		return JSON:encode({status=203, msg=i18n.t('ParamsError')})
	 end
	 
		sqltxt = "select * from Place where chn = "..json_table.chn
		sqltxt2 = "select * from AlgRules where chn = "..json_table.chn
		ret = cpp.sql_select(sqltxt)
		res = cpp.sql_select(sqltxt2)
		ret = JSON:decode(ret)
		res = JSON:decode(res)
		jsonstr={code=200, msg=i18n.t('Suc')}
	
		res["data"][1]["algRule"] = JSON:decode(res["data"][1]["algRule"])
		res["data"][2]["algRule"] = JSON:decode(res["data"][2]["algRule"])
		data = ret["data"][1]
		data["algRule"] = res["data"]
		jsonstr["data"] = data
	-- 返回必须是字符串
		return JSON:encode(jsonstr)
end