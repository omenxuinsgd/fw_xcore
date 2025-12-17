--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/place 就会执行到testaction
function delUseraction(url,context)
   json_table=JSON:decode(context)
	 local jsondata = i18n.isLogin(json_table.token)
	 i18n.setLocale(json_table.lang)
	 if(jsondata["status"] == 200) then
		 sqltxt = string.format("delete from UserInfo where id=%d;",json_table.id)
		 ret=cpp.sql_noselect(sqltxt)
		 jsonstr={}
			jsonstr["data"] = {}
		if(ret==1) then
		   jsonstr["status"]=200
		   jsonstr["msg"]= i18n.t('DelSuc')
		 else
		   jsonstr["status"]=201
		   jsonstr["msg"]= i18n.t('DelFail')
		 end
		  
		 --返回必须是字符串
		 return JSON:encode(jsonstr)
	 else
		return JSON:encode(jsondata)
	 end
end