--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
i18n = (loadfile "lua/I18n.lua")()
function getTopAlarmaction(url,context)
  jsonCox = JSON:decode(context)
	jsonstr = {}
	i18n.setLocale(jsonCox.lang)
	local day = 1
	if(jsonCox.day ~= nil) then
		day = jsonCox.day
	end
	local num = 1
	if(jsonCox.num ~= nil) then
		num = jsonCox.num
	end
	if(day == 1) then
		subtypesql = string.format("select count(*) as total, subType from Alertcap where date(time) = date() group by subType order by total desc limit %d", num)
		subtype = cpp.sql_select(subtypesql)
		local subtypeList = JSON:decode(subtype)
		if(subtypeList["count"] == 0) then
			--返回必须是字符串
			return subtype
		else
			local datas = {}
			local sqls = {}
			for i=1, #subtypeList["data"] do
				table.insert(datas, i, subtypeList["data"][i]["subType"]) 
				local ds = dealSql(subtypeList["data"][i]["subType"], day)
				table.insert(sqls, i, ds)
			end
			local dateList = get_time_list(24)
			table.sort(dateList)
			jsonstr["status"] = 200
			jsonstr["data"] = dealTime(sqls, dateList, "hour")
			jsonstr["legend"] = datas
			jsonstr["timeX"] = dateList
			jsonstr["msg"] = i18n.t('Suc')
			return JSON:encode(jsonstr)
		end
	else
		subtypesql = string.format("select count(*) as total,subType from Alertcap where time >= datetime('now', '-%d days') group by subType order by total DESC limit %d", day, num)
		subtype = cpp.sql_select(subtypesql)
		local subtypeList = JSON:decode(subtype)
		if(subtypeList["count"] == 0) then
			--返回必须是字符串
			return subtype
		else
			local datas = {}
			local sqls = {}
			for i=1, #subtypeList["data"] do
				table.insert(datas, i, subtypeList["data"][i]["subType"]) 
				local ds = dealSql(subtypeList["data"][i]["subType"], day)
				table.insert(sqls, i, ds)
			end
			local dateList = get_date_list(day)
			table.sort(dateList)
			jsonstr["status"] = 200
			jsonstr["data"] = dealTime(sqls, dateList, "time")
			jsonstr["legend"] = datas
			jsonstr["timeX"] = dateList
			jsonstr["msg"] = i18n.t('Suc')
			return JSON:encode(jsonstr)
		end
	end
end

function dealSql(subType, day)

	local sql = string.format("select count(*) as total, date(time) as time, subType from Alertcap where subType = \'%s\' and time >= datetime('now', '-%d days') group by date(time)", subType, day)
	local res = cpp.sql_select(sql)
	if(JSON:decode(res)["count"] > 0) then
		return JSON:decode(res)["data"]
	else
		return {}
	end
	
end

function dealTime(data, dateList, key)
	local result = {}
	if(#data > 0 and #dateList > 0) then
		for i, date in ipairs(dateList) do
			local res = findDate(date, data, key)
			table.insert(result, res)
		end
		return result
	end
	return result
end

function findDate(date,data,key)
	local result = {}
	for i=1, #data do
		local res = {}
		for j=1, #data[i] do
			if(data[i][j][key] == date) then
			-- print(data[i][j][key],'name----------', data[i][j]["subType"], '----time', data[i][j]["time"], date,'total-', data[i][j]["total"])
				res["time"] = date
				res["value"] = tonumber(data[i][j]["total"])
				res["name"] = data[i][j]["subType"]
				break;
			else
				res["time"] = date
				res["value"] = 0
				res["name"] = data[i][j]["subType"]
			end
		end
		table.insert(result, res)
	end
	return result
end

function get_date_list(days)
    local date_list = {}
    local now = os.time()
    
    for i = 0, days - 1 do
        local date = os.date("%Y-%m-%d", now - i * 86400)
        table.insert(date_list, date)
    end
    
    return date_list
end

function get_time_list(num)
	local list = {}
	for i = 0, num -1 do
		local h = i
		if(i<10) then
			h = '0'..i
		end
		table.insert(list, h)
	end
	return list
end