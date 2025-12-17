--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/test 就会执行到testaction
function unbindDeptaction(url,context)
  json_table = JSON:decode(context)
	i18n.setLocale(json_table.lang)
	if(json_table.deptId>0) then
		sqltxt = string.format("update Persons set dept = %d where id = %d;",json_table.deptId,json_table.id)
	else
		sqltxt = string.format("update Persons set dept = 0,deptName='未知' where id=%d;",json_table.id)
	end
	ret=cpp.sql_noselect(sqltxt)
	jsonstr={}
	if(ret==1) then
	  jsonstr["status"]=200
	  jsonstr["msg"]= i18n.t("UnbindOk")
	else
	  jsonstr["status"]=201
	  jsonstr["msg"]= i18n.t("UnbindFail")
	end

	--返回必须是字符串
	return JSON:encode(jsonstr)
	--JSON:encode(json_table)
	--return xxx;
end