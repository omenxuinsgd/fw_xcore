-- 引入函数库
cpp = require("cpp")
-- 引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
function updateAccountaction(url,context)
	json_table = JSON:decode(context)
	jsonstr={}
	jsonstr["data"] = {}
	i18n.setLocale(json_table.lang)
	if(json_table.token==nil) then
		jsonstr["msg"] = "token为空"
		jsonstr["status"] = 203
		return JSON:encode(jsonstr)
	end
	jsondata = i18n.isLogin(json_table.token)
	if(jsondata["status"] ~= 200) then
		return JSON:encode(jsondata)
	end
	local bool = isExists(json_table.username)
	if(bool == 1 and json_table.id == nil) then
		jsonstr["msg"] = "用户已存在"
		jsonstr["status"] = 205
		return JSON:encode(jsonstr)
	end
	
	if(jsondata["status"] == 200) then
		local lastTime = os.time() 
		local token = i18n.generateToken(32)
		local sqltxt = ''
		if(json_table.id ~= nil) then
			sqltxt = string.format("replace into UserInfo(id,username,pwd,count,time, lastTime, token, type) values(%d, \"%s\", \"%s\", 0, %d, %d, \"%s\", %d);",
			json_table.id,
			json_table.username,
			json_table.password,
			json_table.time,
			lastTime,
			token,
			json_table.type)
		else
			sqltxt = string.format("replace into UserInfo(id,username,pwd,count,time, lastTime, token, type) values(null, \"%s\", \"%s\", 0, %d, %d, \"%s\", %d);",
			json_table.username,
			json_table.password,
			json_table.time,
			lastTime,
			token,
			json_table.type)
		end
		
		ret=cpp.sql_noselect(sqltxt)
		if(ret==1) then
		  jsonstr["status"]=200
		  jsonstr["msg"]= i18n.t('UpdateSuc')
		else
		  jsonstr["status"]=201
		  jsonstr["msg"]= i18n.t('UpdateFail')
		end
		-- 返回必须是字符串
		return JSON:encode(jsonstr)
	end
end

function isExists(username)
	local sql = string.format("select * from UserInfo where username=\'%s\';", username)
	local res = cpp.sql_select(sql)
	res = JSON:decode(res)
	if(res['count']>0) then
		return 1
	else
		return 0
	end
end