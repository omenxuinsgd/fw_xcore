--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/getTimeData 就会执行到getTimeMedicalaction
function getTimeMedicalaction(url,context)
	table = JSON:decode(context)
	if(table.way == 'day') then
		info = getCurDayData('Medical')
		
	elseif(table.way == 'week') then
		info = getData(-7, 'Medical')
		
		elseif(table.way == 'month') then
			info = getData(-30, "Medical")
			
	end
  -- info = cpp.sql_select(sql)
	local _,_,y,m,d,h,min,s = string.find('2023-05-26 23:59:59','(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)')
	-- print(os.date("%Y-%m-%d %H:%M:%S",os.time()), os.date('%Y-%m-%d %H:%M:%S',os.time() + 86400), y, m,d,h,min,s)
	return info
end

function getDate(num,year)
	opera = '+'
	if(num<0) then
	 num = math.abs(num)
	 opera = '-'
	end
	arr = ''
	for i=0,num-1,1 do
		if(opera=='-') then
			arr = arr .. os.date("%Y-%m-%d",os.time() - i*86400)..','
		else
			arr = arr .. os.date("%Y-%m-%d",os.time() + i*86400)..','
		end
	end
	arr = string.sub(arr,0,string.len(arr)-1)
	return arr
end

function StrToArr(str)
	local i = 1
  local arr = {}
	local date = ''
	for s in string.gmatch(str,"([%d%.%+%-]+),?") do
		date = s..' 00:00:00'		
		arr[i] = date
		i = i + 1
	end
	return arr
end

function getData(num, table, year)
	local obj = '{'
	datastr = getDate(num)
	dateArr = StrToArr(datastr)
	for i,v in ipairs(dateArr) do
		local data = getDayData(v, table)
		if(year==nil) then
			obj = obj.. '"'..string.sub(v,6,10) ..'":'..data..','
		else
			obj = obj.. '"'..string.sub(v,0,10) ..'":'..data..','
		end
		-- print('---------->>>',coroutine.resume(coroutineFun,v,table))
		-- print('---------------',data, v)
	end
	obj = string.sub(obj,0,string.len(obj)-1)
	obj = obj .. '}'
	return obj
end

function getDayData(date, table)
	local _,_,year,month,day,hour,min,sec = string.find(date,'(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)')
	sql = string.format("select count(*) as total from %s where createTime between \'%s\' and \'%s\';",table,date,os.date("%Y-%m-%d %H:%M:%S",os.time({year=year,month=month,day=day,hour="23",min="59",sec="59"})))
	local info = cpp.sql_select(sql)
	-- print('----------------',sql)
	if(JSON:decode(info)['data'] ~= nil) then
		return JSON:decode(info)['data'][1]['total']
	end
	return 0
end

coroutineFun = coroutine.create(
	function (date, table)
		local _,_,year,month,day,hour,min,sec = string.find(date,'(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)')
		sql = string.format("select count(*) as total from %s where createTime between \'%s\' and \'%s\';",table,date,os.date("%Y-%m-%d %H:%M:%S",os.time({year=year,month=month,day=day,hour="23",min="59",sec="59"})))
		local info = cpp.sql_select(sql)
		if(JSON:decode(info)['data'] ~= nil) then
			return JSON:decode(info)['data'][1]['total']
		end
		return 0
	end
)

function getHour(way)
	local year = os.date('%Y', os.time())
	local month = os.date('%m', os.time())
	local day = os.date('%d', os.time())
	if(way=='string') then 
		local obj = ''
		for i=0,23 do
			if(i<10) then
				obj = obj .. year..'-'..month..'-'..day..' 0'..i..':00:00,'
			else
				obj = obj .. year..'-'..month..'-'..day..' '..i..':00:00,'
			end
		end
		obj = string.sub(obj, 0, string.len(obj) - 1)
		return obj
	else
		local arr = {}
		for i=0, 23 do
			if(i<10) then
				arr[i+1] = year..'-'..month..'-'..day..' 0'..i..':00:00'
			else
				arr[i+1] = year..'-'..month..'-'..day..' '..i..':00:00'
			end
		end
		return arr
	end
	
end

function getHourData(v,table)
  local _,_,year,month,day,hour,min,sec = string.find(v,'(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)')
	sql = string.format("select count(*) as total from %s where createTime between \'%s\' and \'%s\';", table, v, os.date("%Y-%m-%d %H:%M:%S",os.time({year=year,month=month,day=day,hour=hour,min="59",sec="59"})))
	local info = cpp.sql_select(sql)
	-- print('------', sql)
	if(JSON:decode(info)['data']~=nil) then
		return JSON:decode(info)['data'][1]['total']
	end
	return 0
end

function getCurDayData(table)
	local str = "{"
	local hourDataArr = getHour('array')
	for i,v in ipairs(hourDataArr) do
		local data = getHourData(v,table)
		str = str.. '"'..string.sub(v,12,13) ..'":'..data..','
	end
	str = string.sub(str, 0, string.len(str) - 1)
	str = str .. "}"
	return str
end