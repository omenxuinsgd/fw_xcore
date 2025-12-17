-- 引入系统随机数生成器
math.randomseed(os.time())
--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
--http请求：http://127.0.0.1:10010/Api2/system 就会执行到systemaction
function loginaction(url,context)
	json_table=JSON:decode(context)
	local lang = 'zh-cn'
	jsonstr={}
	jsonstr["data"] = {}
	if(json_table.lang ~= nil) then
		lang = json_table.lang
	end
	i18n.setLocale(lang)
	if(json_table["username"] == nil or json_table["pwd"] == nil) then
		jsonstr["status"] = 205
		jsonstr["msg"] = i18n.t('ParamsError')..'[username][password]'
		return JSON:encode(jsonstr)
	end
	if(json_table["count"] == nil) then
		json_table["count"] = 5
	end
   --返回的是字符串
  local sqltxt = string.format("select * from UserInfo where username = \"%s\";",json_table.username);
  ret=cpp.sql_select(sqltxt)
	json_res = JSON:decode(ret)
	-- print('==================', ret)
	if(json_res['count'] > 0 and json_table.auth ~= nil) then
		sql = string.format("update UserInfo set count = 0 where username = \'%s\';", json_table.username)
		cpp.sql_noselect(sql)
		local data = isToken(json_res["data"][1]["lastTime"], 86400, json_table.username)
		return i18n.response(200, i18n.t('LoginOk'), data)
	end
  if(json_res['count']>0) then
		-- print('------------', json_res['count'])
		if(json_res['data'][1]["pwd"] == json_table.pwd) then
			if(tonumber(json_res['data'][1]['count']) > json_table.count) then
				jsonstr["status"] = 203
				jsonstr["msg"] = i18n.t('AccountLock')
			else
				sql = string.format("update UserInfo set count = 0 where username = \'%s\';", json_table.username)
				cpp.sql_noselect(sql)
				local data = isToken(json_res["data"][1]["lastTime"], 86400, json_table.username)
				return i18n.response(200, i18n.t('LoginOk'), data)
			end
		else
			sql = string.format("update UserInfo set count=count+1 where username = \"%s\";",json_table.username)
			cpp.sql_noselect(sql)
			sqlsel = string.format("select * from UserInfo where username=\'%s\';", json_table.username)
 		  res = cpp.sql_select(sqlsel)
			data = JSON:decode(res)
			if(tonumber(data["data"][1]["count"])>json_table.count) then
				jsonstr["status"]=203
				jsonstr['msg']= i18n.t('AccountLock')
			else 
				jsonstr["status"]=201
				jsonstr["msg"]= i18n.t("LoginFail")
			end
		end
			
  else
		jsonstr["status"] = 204
		jsonstr["msg"] = i18n.t("AccountNot")
			
  end
    --返回必须是字符串
    return JSON:encode(jsonstr)
 end

-- 判断是否存在token和是否过期
function isToken(lastTime, expires, username)
	local timestamp = os.time()
	if(timestamp - tonumber(lastTime) > expires) then
		local token = i18n.generateToken(32) -- 生成一个长度为32的token
		sqlupdate = string.format('update UserInfo set token=\"%s\",lastTime=%d where username=\"%s\";',token, timestamp, username)
		cpp.sql_noselect(sqlupdate)
	end
	sql = string.format("select id,username,type,time,token,pwd from UserInfo where username=\'%s\';", username)
	local res = cpp.sql_select(sql)
	local data = JSON:decode(res)
	local userinfo = data["data"][1]
	return userinfo
end