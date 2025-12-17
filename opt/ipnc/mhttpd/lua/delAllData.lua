--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/delAllData 就会执行到delAllDataaction
function delAllDataaction(url,context)
   json_table=JSON:decode(context)
	 local res = i18n.isLogin(json_table.token)
	 i18n.setLocale(json_table.lang)
	 jsonstr={}
	 if(res["status"] == 200 or json_table.code == 'm51c_aibox') then
		sqltxt = "delete from Facecap;"
		sqltxt1 = "delete from Alertcap;"
		sqltxt2 = "delete from Human;"
		sqltxt3 = "delete from CarNo;"
		sqltxt4 = "delete from Cycle;"
		sqltxt5 = "delete from Vehicle;"
		sqltxt6 = "delete from FaceRecord;"
		sqltxt7 = "delete from VehicleRecord;"
		sqltxt8 = "delete from Logs;"
		
		ret=cpp.sql_noselect(sqltxt)
		ret1=cpp.sql_noselect(sqltxt1)
		ret2=cpp.sql_noselect(sqltxt2)
		ret3=cpp.sql_noselect(sqltxt3)
		ret4=cpp.sql_noselect(sqltxt4)
		ret5=cpp.sql_noselect(sqltxt5)
		ret6=cpp.sql_noselect(sqltxt6)
		ret7=cpp.sql_noselect(sqltxt7)
		ret8 = cpp.sql_noselect(sqltxt8)
		if(ret == 1 and ret1==1 and ret2 == 1 and ret3==1 and ret4==1 and ret5==1 and ret6==1 and ret7==1 and ret8 == 1) then
		  jsonstr["status"]=200
		  jsonstr["msg"]= i18n.t('DelSuc')
		else
		  jsonstr["status"]=201
		  jsonstr["msg"]= i18n.t('DelFail')
		end
	 else
		jsonstr = res
	 end
   
   --返回必须是字符串
   return JSON:encode(jsonstr)
end