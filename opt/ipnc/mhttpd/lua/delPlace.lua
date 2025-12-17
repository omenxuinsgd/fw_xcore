--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/delPlace 就会执行到delPlaceaction
function delPlaceaction(url,context)
  json_table=JSON:decode(context)
	jsonstr = {}
	if json_table == nil then
		json_table = {}
	end
	i18n.setLocale(json_table.lang)
	if json_table.chn == nil or json_table.chn == "" then
		return JSON:encode({status=203, message='参数缺少：chn',data={}})
	end
	check_sql_res = cpp.sql_select("select chn from Place order by chn desc limit 1;")
	res = tonumber(JSON:decode(check_sql_res)["data"][1]["chn"])
	if(json_table.chn > res) then
		jsonstr["status"] = 200
		jsonstr["msg"] = i18n.t('ChnNotExists')
		return JSON:encode(jsonstr)
	end
	if(res ~= json_table.chn) then
		jsonstr["status"] = 203
		jsonstr["msg"] = i18n.t('DelChannel')..res..i18n.t('Channel')
		return JSON:encode(jsonstr)
	end
	cpp.place_delPull(json_table.chn)
	-- 删除规则
	sqltxt = string.format("delete from AlgRules where chn = %d;", json_table.chn)
	ret=cpp.sql_noselect(sqltxt)
	if(ret==1) then
		jsonstr["status"]=200
		jsonstr["msg"]= i18n.t('DelSuc')
	else
		jsonstr["status"]=201
		jsonstr["msg"]= i18n.t('DelRules')
	end
  return JSON:encode(jsonstr)
end