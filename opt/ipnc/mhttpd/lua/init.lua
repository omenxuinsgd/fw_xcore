cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()

-- 校验ip 变更后的影响
function updateMp4Ip() 
		local place = cpp.sql_select("select * from Place where chn < 16 and deviceType = 'MP4'")
		local json_table=JSON:decode(place)
		if(json_table["count"] > 0) then
		
			for i=1, #json_table["data"] do
				local link = json_table["data"][i]["rtsp"]
				local fip = string.find(link, '/sd/')
				fip = string.sub(link, fip, string.len(link))
				local sql = string.format("update Place set rtsp=\'%s\' where chn = %d", fip, tonumber(json_table["data"][i]["chn"]))
				cpp.sql_select(sql)
			end
			
		end
end

-- 校验是否
function checkModelAudio()
	res = cpp.sql_select("select count(*) as total from AudioFiles;")
	ret = cpp.sql_select("select count(*) as total from AlarmType;")

	aft = tonumber(JSON:decode(ret)["data"][1]["total"])
	att = tonumber(JSON:decode(res)["data"][1]["total"])
	
	if(att ~= aft) then
		len = aft - att
		if(len > 0) then
			for i = 1, len do
				cpp.sql_select("insert into AudioFiles(id,fileName,path) values(null,'无','无');")
			end
		end
	end
end

function InsertModel(num,name,belong,target,e_name,e_target)
-- 插入报警模型
	res = cpp.sql_select('select id from AlarmType where id = '..num..';')
	if(JSON:decode(res)["data"]==nil) then
		sql = string.format("insert into AlarmType(id,name,belong,target,alarmCount,alarmTime,loop,enable,display,e_name,e_target) values(%d,\"%s\",%d,\"%s\",3,1000,1,1,1,\"%s\",\"%s\");",num,name,belong,target,e_name,e_target)
		cpp.sql_noselect(sql)
		cpp.sql_noselect("insert into AudioFiles(id,fileName,path) values("..num..",'无','无');")
	end
end

-- 插入数据到表 -- 2025-12-05
-- @param tables 表名
-- @param data 数据
function InsertTableData(tables,data)
	if(tables == nil or data == nil) then
		return
	end
	local ret = cpp.sql_select(string.format("select * from %s where sceneName = \"%s\";", tables, data["sceneName"]))
	if(JSON:decode(ret)["data"]==nil) then
		local keys = ''
		local values = ''
		for key in pairs(data) do
			keys = keys .. key .. ','
			values = values .. '"' .. data[key] .. '",'
		end
		keys = string.sub(keys, 1, string.len(keys) - 1)
		values = string.sub(values, 1, string.len(values) - 1)
		local sql = string.format("replace into %s(%s) values(%s);", tables, keys, values)
		cpp.sql_noselect(sql)
	end
end

-- 检测字段是否存在并插入表字段
function CheckField(table,field,t,default)
	ret = cpp.sql_noselect('select '..field..' from '..table..';')
	if(ret~=1) then
		if(default == nil) then
			sql = string.format("alter table %s add %s %s default '';",table,field,t)
		end
		local types = type(default)
		-- print('---------------------------', types)
		if(default~=nil and types == 'number') then
			sql = string.format("alter table %s add %s %s default %d;", table, field, t, default)
		elseif(default~=nil and types == 'string') then
			sql = string.format('alter table %s add %s %s default \'%s\'', table, field, t, default)
		end
		local result = cpp.sql_noselect(sql)
		-- print('--------============', sql, result)
	end
end

-- 更新字段
function UpdateField(table, field, val, id)
	ret = cpp.sql_noselect("select "..field..' from '..table..';')
	if(ret == 1) then
		local sql = string.format("update "..table.." set "..field.." = "..val.." where id="..id)
		cpp.sql_noselect(sql)
	end
end

-- 修改表字段
function EditField(table, field,newField) 
	local res = cpp.sql_noselect('select '..field.. ' from '..table..';')
	-- print('-----------------------',res)
	if(res == 1) then
		local sql = string.format("alter table %s rename column %s to %s;", table, field, newField)
		-- print('-----------------------', sql)
		local editRes = cpp.sql_noselect(sql)
		-- print('======================',editRes)
	end
end
-- 删除字段
function DelField(table, field)
	local res = cpp.sql_noselect('select '..field.. ' from '..table..';')
	if(res == 1) then
		sqlTxt = "alter table "..table.." drop column "..field..";"
		-- print('------------------------------',sqlTxt)
		reee = cpp.sql_noselect(sqlTxt)
		-- print('===============================',reee)
	end
end

-- 检查触发器是否存在并创建新触发器
function CheckTriggerExist(table,triggerName,newTriggerName,field)
	local sql = string.format("select name from sqlite_master where type='trigger' and tbl_name='%s' and name='%s';",table, triggerName)
	local res = cpp.sql_noselect(sql)
	if(res==1) then
		-- 删除原来的触发器
		local sql_drop = string.format("drop trigger %s",triggerName)
		cpp.sql_noselect(sql_drop)
	end
	-- 创建新触发器
	local sql_create = string.format("CREATE TRIGGER %s after insert on %s when (select count(*) from %s) > (select %s from ParamsSet) begin delete from %s where id in (select id from %s order by time asc limit 5000);insert into Logs(type,desc,ip,time) values('系统','触发器删除数据5000','localhost',datetime('now','localtime'));end", newTriggerName, table, table, field, table, table)
	local result = cpp.sql_noselect(sql_create)
end

-- 添加数据到数据表
function InsertTable(table, id, name, idx, createTime)
		local sql = string.format("replace into %s(id,name,idx,createTime) values(%d,\"%s\",%d,\"%s\");",table, id, name, idx, createTime)
		-- print('------------------------insert',sql)
		cpp.sql_noselect(sql)
end

function onInitaction()
	checkModelAudio()
	-- updateMp4Ip()
	-- 系统配置
	local sys = cpp.sql_istable("System")
	if(sys~=1) then
	cpp.sql_noselect("create table System(id INTEGER, hwVer text,fwVer text,deviceId text,cpuUseRate text,cpuTemp text,boardTemp text,serialNum text,megVer text,totalRam text,useRam text,storage text,useStorage text,webVer text,deviceMode text, eMMc, primary key(id);")
	else
	cpp.sql_select("select * from System;")
	end
	
	--登录
	local login = cpp.sql_istable("UserInfo")
	if(login~=1) then
		cpp.sql_noselect("create table UserInfo(id INTEGER,username text, pwd text, count INTEGER, time INTEGER,primary key(id));")
	else
		cpp.sql_select("select * from UserInfo;")
	
	end
	-- --系统参数
	local paramset = cpp.sql_istable("ParamsSet")
	if(paramset~=1) then
		cpp.sql_noselect("create table ParamsSet(id INTEGER,security INTEGER,storage INTEGER,capStorage INTEGER,lanMark INTEGER, bgLevel INTEGER,reliablity INTEGER, regCache INTEGER,capCache INTEGER,rtsp INTEGER,deviceName TEXT,retryImg INTEGER,interval INTEGER,imgStream INTEGER,auth INTEGER,loginLimit INTEGER,unlockTime INTEGER,enable INTEGER, addr TEXT,port INTEGER, showLog INTEGER, language TEXT, primary key(id));")
	else
		cpp.sql_select("select * from ParamsSet;")
	end
	
  --在线升级设置
  local ret = cpp.sql_istable("OnlineUpgrade")
  if(ret~=1) then
    cpp.sql_noselect("CREATE table OnlineUpgrade(id INTEGER,auto INTEGER,week TEXT,start TEXT,end TEXT,addr TEXT,path TEXT,username TEXT,password TEXT,primary key(id));")
  else
    cpp.sql_select("select * from OnlineUpgrade;")
  end
	
	--网络设置
	local network = cpp.sql_istable("Network")
	if(network~=1) then
		cpp.sql_noselect("CREATE table Network(id INTEGER,ip TEXT,mask TEXT,gateway TEXT,mac TEXT,dhcp INTEGER,dns0 TEXT,dns1 TEXT,enable INTEGER, primary key(id));")
	else
		cpp.sql_select("select * from Network;")
	end
	
	--日志表
	local nlog = cpp.sql_istable("Logs")
	if(nlog~=1) then
		cpp.sql_noselect("create table Logs(id INTEGER,type text,desc text, ip text, time text,primary key(id));")
	else
		cpp.sql_select("select * from Logs;")
	end
	
	--对接服务器设置
	local ntp = cpp.sql_istable("Remote")
	if(ntp~=1) then
		cpp.sql_noselect("create table Remote(id INTEGER, ws text,wsInterval INTEGER,ntpEnable integer,domain text,retry integer, ntpInterval integer,custom text, zone text, primary key(id));")
	else 
		cpp.sql_select("select * from Remote;")
	end
	
	--GA/T 1400
	local gat = cpp.sql_istable("Gat")
	if(gat~=1) then
		cpp.sql_noselect("create table Gat(id INTEGER,gatEnable integer,serial01 text,serial02 text,serverIp text,username text,password text,syncTime integer,syncInterval integer,retryCount integer, retryInterval integer,view integer,keep integer,bgImgEnable integer,collectEnable integer,collectAuth integer,collectPort integer,collectUname text,collectPwd text,interval integer,primary key(id));")
	else
		cpp.sql_select("select * from Gat;")
	end
	
	--GB28181
	local gb = cpp.sql_istable("Gb281")
	if(gb~=1) then
		cpp.sql_noselect("create table Gb281(id INTEGER,SipServerIp text,SipServerPort integer,SipServerId text,LoginDomain text,UserId text,UserPwd text,DevPort integer,TransUDP integer,AudioId text,AlaramId text,DeviceName text,HeartBeatTime integer,ExpiresTime integer,MaxHeartBeatTimes integer,nUnregister integer,bEnableGB28181 integer,primary key(id));")
	else
		cpp.sql_select("select * from Gb281;")
	end
	
	--通道设置
	local chn = cpp.sql_istable("Chn")
	if(chn~=1) then
		cpp.sql_noselect("create table Chn(id integer,position text,name text,floor integer, tude TEXT, primary key(id));")
	else
		cpp.sql_select("select * from Chn;")
	end
	
	--部门档案
	local dept = cpp.sql_istable("Dept")
	if(dept~=1) then
		cpp.sql_noselect("create table Dept(id integer,deptName text, parkId INTEGER, primary key(id));")
	else
		cpp.sql_select("select * from Dept;")
	end
	
	-- 园区企业
	local park = cpp.sql_istable("Park")
	if(park~=1) then
		cpp.sql_noselect("create table Park(id INTEGER, enterprise TEXT, creditCode TEXT, sort INTEGER, remark TEXT, primary key(id));")
	else
		cpp.sql_select("select * from Park;")
	end
	
	--人员档案
	local person = cpp.sql_istable("Persons")
	if(person~=1) then
		cpp.sql_noselect("create table Persons(id INTEGER,faceImg text,imageId text,token text,desc text,unit TEXT,dept INTEGER,name text,telphone text, gender text,deptName TEXT,parkId INTEGER, primary key(id));")
	else
		cpp.sql_select("select * from Persons;")
	end
	
	--车辆档案
	local car = cpp.sql_istable("Car")
	if(car~=1) then
		cpp.sql_noselect("create table Car(id INTEGER,vehicleImg text,type text,name text,unit text,carNo text UNIQUE, deptName TEXT, gender TEXT, telphone TEXT, primary key(id));")
	else
		cpp.sql_select("select * from Car;")
	end
	
	--警戒抓拍
	local Alert= cpp.sql_istable("Alertcap")
	if(Alert~=1) then
		cpp.sql_noselect("create table Alertcap(id INTEGER,imgPath text,name text,channelNum integer,trackId integer,alarmType text,subType text,areaType text,target text,time text,rule text,polygon text,primary key(id));")
	else
		cpp.sql_select("select * from Alertcap;")
	end
	
	-- 抓拍查询
	local Face = cpp.sql_istable("Facecap")
	if(Face~=1) then
		cpp.sql_noselect("create table FaceCap(id INTEGER,imgPath text,pathFull text, name text, channelNum INTEGER, trackId integer, sex text, cap text, mask text, glass text, hair text, mustache text, age integer, time text,primary key(id));")
	else 
		cpp.sql_select("select * from FaceCap;")
	end
	
	--报警类型
	local AT = cpp.sql_istable("AlarmType")
	if(AT~=1) then
		cpp.sql_noselect("create table AlarmType(id INTEGER, name text,belong integer, target TEXT, alarmCount INTEGER default 3, alarmTime INTEGER default 1000, loop INTEGER default 1, enable INTEGER, display INTEGER default 1, e_target TEXT, e_name TEXT, primary key(id));")
	else 
		cpp.sql_select("select * from AlarmType;")
	end
	
	--通道类型
	local chnType = cpp.sql_istable("ChnType")
	if(chnType~=1) then
		cpp.sql_noselect("create table ChnType(id INTEGER, name text, target TEXT, e_name TEXT default '', e_target TEXT default '', primary key(id));")
	else 
		cpp.sql_select("select * from ChnType;")
	end
	
	--布点设置
	local place = cpp.sql_istable("Place")
	if(place~=1) then
		cpp.sql_noselect("create table Place(chn Integer, chnName TEXT, type INTEGER, rtsp text, enable integer, deviceId text, deviceType text, connectMode TEXT, codeMode TEXT, point TEXT primary key(chn));")
	else 
		cpp.sql_select("select * from Place;")
	end
	
	-- 音频文件
	local files = cpp.sql_istable("AudioFiles")
	if(files~=1) then
		cpp.sql_noselect("create table AudioFiles(id INTEGER,fileName text, path text, primary key(id));")
	else 
		cpp.sql_select("select * from AudioFiles;")
	end 
	-- FTP
	local ftp = cpp.sql_istable('Ftp')
	if(ftp~=1) then
		cpp.sql_noselect("create table Ftp(id INTEGER,ip TEXT,port INTEGER,username TEXT,pwd TEXT,dir TEXT,type TEXT,primary key(id));")
	else
		cpp.sql_select("select * from Ftp;")
	end
	
	-- 人形表
	local human = cpp.sql_istable('Human')
	if(human~=1) then
		cpp.sql_noselect("create table Human(id INTEGER,imgPath TEXT,pathFull TEXT,name TEXT,channelNum INTEGER,trackId INTEGER,sex INTEGER, clothes TEXT,pants TEXT,bags TEXT,cap TEXT,time TEXT, hair TEXT,primary key(id));")
	else
		cpp.sql_select('select * from Human;')
	end
	-- 机动车表
	local vehicle = cpp.sql_istable('Vehicle')
	if(vehicle~=1) then
		cpp.sql_noselect("create table Vehicle(id INTEGER,imgPath TEXT,pathFull TEXT,name TEXT,channelNum INTEGER,trackId INTEGER,vehicleType TEXT,vehicleColor TEXT, vehicleDirection TEXT,vehicleBrand TEXT,vehicleSpecial TEXT,time TEXT,primary key(id));")
	else
		cpp.sql_select('select * from Vehicle;')
	end
	-- 非机动车表
	local Cycle = cpp.sql_istable('Cycle')
	if(Cycle~=1) then
		cpp.sql_noselect("create table Cycle(id INTEGER,imgPath TEXT,pathFull TEXT,name TEXT,channelNum INTEGER,trackId INTEGER,cycleType TEXT,time TEXT,primary key(id));")
	else
		cpp.sql_select('select * from Cycle;')
	end
	-- 车牌表
	local CarNo = cpp.sql_istable('CarNo')
	if(CarNo~=1) then
		cpp.sql_noselect("create table CarNo(id INTEGER,imgPath TEXT,pathFull TEXT, name TEXT,channelNum INTEGER,trackId INTEGER,plateType TEXT,plateColor TEXT,carNo TEXT,time TEXT,primary key(id));")
	else
		cpp.sql_select('select * from CarNo;')
	end
	
	-- 人脸识别
	local FaceRecord = cpp.sql_istable('FaceRecord')
	if(FaceRecord~=1) then 
		cpp.sql_noselect("create table FaceRecord(id INTEGER,imgPath TEXT,faceImg TEXT,trackId INTEGER,channelName TEXT,channelNum INTEGER,reliablity TEXT,name TEXT,deptName TEXT,gender TEXT, telphone TEXT,time TEXT,primary key(id));")
	else 
		cpp.sql_select('select * from FaceRecord;')
	end
	-- 车辆识别
	local VehicleRecord = cpp.sql_istable('VehicleRecord')
	if(VehicleRecord~=1) then 
		cpp.sql_noselect("create table VehicleRecord(id INTEGER,imgPath TEXT,vehicleImg TEXT,trackId INTEGER,channelName TEXT,channelNum INTEGER,carNo TEXT,name TEXT,deptName TEXT,gender TEXT, telphone TEXT,time TEXT,primary key(id));")
	else 
		cpp.sql_select('select * from VehicleRecord;')
	end
	-- WiFi
	local WiFi = cpp.sql_istable('Wifi')
	if (WiFi ~= 1) then
		cpp.sql_noselect("create table Wifi(id INTEGER,szWiFiSSID TEXT,szWiFiPwd TEXT,nWiFiEncryMode INTEGER,nEnableWiFi INTEGER,szWiFiIP TEXT,szWiFiMasK TEXT,szWiFiGateWay TEXT,szWiFiDNS TEXT,nEnableWiFiDHCP INTEGER, primary key(id));")
	else
		cpp.sql_select("select * from Wifi;")
	end
	
	--4G
	local g = cpp.sql_istable("Sim")
	if (g~= 1) then 
		cpp.sel_noselect("create table Sim(id INTEGER,username TEXT, password TEXT, APN TEXT, phone TXET, phone0 TEXT, phone1 TEXT, phone2 TEXT,phone3 TEXT, primary key(id));")
	else
		cpp.sql_select("select * from Sim;")
	end
	
	-- 上报
	local u = cpp.sql_istable('ReportSet')
	if (u~=1) then
		cpp.sql_noselect('create table ReportSet(id INTEGER, way TEXT, setting TEXT, primary key(id));')
	else
		cpp.sql_select('select * from ReportSet;')
	end
	
	-- 网关
	local gateway = cpp.sql_istable('Gateway')
	if (gateway~=1) then
		cpp.sql_noselect('create table Gateway(id INTEGER, gateway_code TEXT, gateway_name TEXT,supplier TEXT, gateway_type TEXT, gateway_model TEXT,install_date DATE, frequncey INTEGER, state INTEGER, primary key(id));')
	else
		cpp.sql_select('select * from Gateway;')
	end
	
	-- modbus
	local modbus = cpp.sql_istable('Modbus')
	if(modbus~=1) then
		cpp.sql_noselect('create table Modbus(id INTEGER, enable INTEGER, type TEXT, name TEXT, unit TEXT, deviceAddr TEXT, dataAddr TEXT, count INTEGER, numerical INTEGER, low INTEGER, high INTEGER, osd INTEGER, way TEXT, primary key(id));')
	else
		cpp.sql_select('select * from Modbus')
	end
	
	-- medical -- 2023-10-15 添加医疗表
	local medical = cpp.sql_istable('Medical')
	if(medical~=1) then
		cpp.sql_noselect('create table Medical(id INTEGER, type TEXT, data INTEGER, channel TEXT, createTime TEXT, primary key(id));')
	else
		cpp.sql_select('select * from Medical')
	end

	--场景表 -- 2025-12-05 添加场景表
	local scene = cpp.sql_istable("Scene")
	if(scene~=1) then
		cpp.sql_noselect("CREATE table Scene(id INTEGER,sceneName TEXT UNIQUE, enName TEXT, enable INTEGER, desc TEXT, display INTEGER, audio INTEGER, audioFile TEXT, primary key(id));")
	else
		cpp.sql_select("select * from Scene;")
	end

	--场景配置表 -- 2025-12-05 添加场景配置表
	local sceneConfig = cpp.sql_istable("SceneConfig")
	if(sceneConfig~=1) then
		cpp.sql_noselect("CREATE table SceneConfig(id INTEGER,sceneName TEXT, config TEXT default '{}', primary key(id));")
	else
		cpp.sql_select("select * from SceneConfig;")
	end

	-- 事件表 -- 2025-12-05 添加事件表
	local eventSnap = cpp.sql_istable("EventSnap")
	if(eventSnap~=1) then
		cpp.sql_noselect("CREATE table EventSnap(id INTEGER, chn INTEGER,name TEXT, trackId INTEGER, imgUrl TEXT, event TEXT, score TEXT, screenName TEXT, remark TEXT default '', remark1 TEXT default '', remark2 TEXT default '', remark3 TEXT default '', remark4 TEXT default '', primary key(id));")
	else
		cpp.sql_select("select * from EventSnap;")
	end
	
	-- insert into AlarmType
	InsertModel(35,'非机动车禁停',5,'车','No parking', 'vehicle')
	InsertModel(36,'非机动车离开',5,'车','Cycle left','vehicle')
	InsertModel(37,'骑车未带头盔',3,'人','Cycle no cap', 'human')
	InsertModel(38,'机动车超数',5,'车','Vehicle over','vehicle')
	InsertModel(39,'机动车少数',5,'车','Vehicle less','vehicle')
	InsertModel(40,'危化品车禁入',5,'车','Special vehicle forbid','vehicle')
	-- add model by 2023-07-27
	InsertModel(41, '骑摩托车加油', 3, '人', 'drive motorcyle in petrol station', 'human')
	InsertModel(42, '卸油不规范', 3, '物', 'Oil trucks release static electricity', 'things')
	-- add model by 2023-08-31
	InsertModel(43, '正在作业标识', 3, '物', 'Working sign', 'things')
	
	--update web version
	-- cpp.sql_noselect("update System set webVer='23-0905' where id = 1;")
	
	-- 删除添加错误的字段(注意：删除字段语句执行不成功)
	-- DelField('Cycle', 'reliabiloity') --2023-06-19
	-- DelField('CarNo', 'reliabiloity') --2023-06-19
	
	-- CheckField('CarNo', 'tesss', 'TEXT')
	-- 编辑字段名
	-- EditField('carNo', 'tesss', 'test')
	EditField('Cycle', 'reliabiloity', 'reliability') --2023-06-23
	EditField('CarNo', 'reliabiloity', 'reliability') --2023-06-23
	
	-- check field and add
	CheckField('ParamsSet','copyright','TEXT') -- add copyright to ParamsSet
	CheckField('Place', 'osd', 'TEXT') -- add osd to Place 2023-06-12
	CheckField('Facecap', 'reliability', 'TEXT') -- add reliablity to Facecap 2023-06-19
	CheckField('Human', 'reliability', 'TEXT') -- add reliability to Human 2023-06-19
	CheckField('Vehicle', 'reliability', 'TEXT') --add reliability to Vehicle 2023-06-19
	CheckField('Cycle', 'reliability', 'TEXT') -- add reliability to Cycle 2023-06-19
	CheckField('CarNo', 'reliability', 'TEXT') -- add reliability to CarNo 2023-06-19
	
	CheckField('ParamsSet', 'alarmVideo', 'INTEGER', 0) -- add alarmVideo to ParamsSet 2023-07-03
	CheckField('ParamsSet', 'alarmVideoTime', 'INTEGER', 20) -- add alarmVideoTime ParamsSet 2023-07-03
	
	-- update trigger
	-- CheckTriggerExist('Facecap','faceCapKeepRows', 'facecapLimitTrigger', 'capCache') -- del old trigger and add new trigger 2023-07-03
	-- CheckTriggerExist('Human', 'humanKeepRows', 'humanLimitTrigger', 'capCache') -- del old trigger and add new trigger 2023-07-03
	-- CheckTriggerExist('Vehicle', 'vehicleKeepRows', 'vehicleLimitTrigger', 'capCache') -- del old trigger and add new trigger 2023-07-03
	-- CheckTriggerExist('Cycle', 'cycleKeepRows', 'cycleLimitTrigger','capCache') -- del old trigger and add new trigger 2023-07-03
	-- CheckTriggerExist('CarNo', 'carNoKeepRows', 'carnoLimitTrigger', 'capCache') -- del old trigger and add new trigger 2023-07-03
	-- CheckTriggerExist('FaceRecord', 'faceRecordKeepRows', 'faceRecordTrigger','regCache') -- del old trigger and add new trigger 2023-07-03
	-- CheckTriggerExist('VehicleRecord', 'vehicleRecordKeepRows', 'vehicleRecordTrigger', 'regCache') -- del old trigger and add new trigger 2023-07-03
	-- CheckTriggerExist('Alertcap', 'alertCapKeepRows', 'alertCapTrigger', 'capCache') -- del old trigger and add new trigger 2023-08-18
	
	-- update trigger and insert log
	CheckTriggerExist('Facecap','facecapLimitTrigger', 'facecapLimitTrigger', 'capCache') -- del old trigger and add new trigger 2023-08-18
	CheckTriggerExist('Human', 'humanLimitTrigger', 'humanLimitTrigger', 'capCache') -- del old trigger and add new trigger 2023-08-18
	CheckTriggerExist('Vehicle', 'vehicleLimitTrigger', 'vehicleLimitTrigger', 'capCache') -- del old trigger and add new trigger 2023-08-18
	CheckTriggerExist('Cycle', 'cycleLimitTrigger', 'cycleLimitTrigger','capCache') -- del old trigger and add new trigger 2023-08-18
	CheckTriggerExist('CarNo', 'carnoLimitTrigger', 'carnoLimitTrigger', 'capCache') -- del old trigger and add new trigger 2023-08-18
	CheckTriggerExist('FaceRecord', 'faceRecordTrigger', 'faceRecordTrigger','regCache') -- del old trigger and add new trigger 2023-08-18
	CheckTriggerExist('VehicleRecord', 'vehicleRecordTrigger', 'vehicleRecordTrigger', 'regCache') -- del old trigger and add new trigger 2023-08-18
	CheckTriggerExist('Alertcap', 'alertCapTrigger', 'alertCapTrigger', 'capCache') -- del old trigger and add new trigger 2023-08-18
	
	UpdateField('AlarmType', 'belong', 5, 13) --update alarmtype belong by 2023-08-08
	UpdateField('AlarmType', 'e_name', "'Mess stacking'", 9) --update alarmtype e_name by 2023-08-29
	UpdateField("AlarmType", 'name', "'正在作业标识'", 43) --update alarmtype e_name by 2023-09-04
	UpdateField("AlarmType", 'e_name', "'Safecap'", 1) --update alarmtype e_name by 2023-09-05
	UpdateField("AlarmType", 'e_name', "'Mask'", 2) --update alarmtype e_name by 2023-09-05
	UpdateField("AlarmType", 'e_name', "'Safecap'", 1) --update alarmtype e_name by 2023-09-05
	UpdateField("AlarmType", 'name', "'人员离开'", 34) --update alarmtype name by 2023-09-05
	UpdateField("AlarmType", 'e_name', "'Human left'", 34) --update alarmtype e_name by 2023-09-05
	UpdateField("AlarmType", 'e_name', "'Cycle forbid'", 35) --update alarmtype e_name by 2023-09-05
	UpdateField("AlarmType", 'e_name', "'Riding without cap'", 37) --update alarmtype e_name by 2023-09-05
	UpdateField("AlarmType", 'e_name', "'Drive motorcyle in petrol station'", 41) --update alarmtype e_name by 2023-09-05
	
	-- sim表添加4G状态
	CheckField('Sim', 'state', 'TEXT', '{}') -- add state to Sim 2023-10-12
	-- wifi ap
	CheckField('Wifi', 'setting', 'TEXT', '{}') -- add setting to Wifi 2023-10-12
	-- 全局添加喇叭音频音量
	CheckField('ParamsSet','loudspeakerVolume', 'INTEGER', 80) -- add loudspeakerVolume to ParamsSet 2023-10-13
	-- 全局添加麦克风音频音量
	CheckField('ParamsSet','microphoneVolume', 'INTEGER', 80) -- add microphoneVolume to ParamsSet 2023-10-13
	-- 全局添加平台连接
	CheckField('System','state', 'INTEGER', 0) -- add microphoneVolum to ParamsSet 2023-10-13
	--update web version
	-- cpp.sql_noselect("update System set webVer='23-1015' where id = 1;")
	-- 服务器设置添加时间戳字段
	CheckField('Remote', 'time', 'INTEGER', 0) -- add time to Remote 2023-11-01
	--update web version
	-- cpp.sql_noselect("update System set webVer='23-1101' where id = 1;")
	
	-- chn plan 点位添加平面图json
	CheckField('Chn', 'plan', 'TEXT', '{}') -- add plan to Chn 2023-11-06
	
	-- 全局属性添加报警音频使能 default 关闭
	CheckField('ParamsSet', 'audioEnable', 'INTEGER', 0) -- add audioEnable to ParamsSet 2023-11-15
	--update web version
	-- cpp.sql_noselect("update System set webVer='23-1115' where id = 1;")
	
	-- update 危化品车禁入 为 特殊车辆禁入
	UpdateField('AlarmType', 'name', "'特殊车辆禁入'", 40) -- Update alarmType name by 2023-11-21
	
	-- 添加单人滞留模型 add model by 2024-01-03
	InsertModel(44, '人员滞留', 5, '人', 'Retention', 'human')
	
	--update web version
	-- cpp.sql_noselect("update System set webVer='23-0103' where id = 1;")
	
	-- 添加人员求救模型 add model by 2024-01-11
	InsertModel(45, '人员求救', 6, '人', 'Helpup', 'human')
	
	-- 人脸表添加是否黑白名单
	CheckField('Persons','list', 'INTEGER', 0) -- add list to Persons by 2024-01-03 defaukt 0 无 | 1白名单 2黑名单 3陌生人
	
	-- 人像库 PortraitLibrary -- 2023-01-03 添加人像库表
	local portlib = cpp.sql_istable('PortraitLibrary')
	if(portlib~=1) then
		cpp.sql_noselect('create table PortraitLibrary(id INTEGER, name TEXT, idx INTEGER UNIQUE, createTime TEXT, primary key(id));')
	else
		cpp.sql_select('select * from PortraitLibrary')
	end
	
	-- 人像库 添加默认数据 1 白名单  2 黑名单 3 陌生人
	InsertTable("PortraitLibrary", 1, "白名单", 1, "2024-01-04 14:05:00")
	InsertTable("PortraitLibrary", 2, "黑名单", 2, "2024-01-04 14:05:00")
	InsertTable("PortraitLibrary", 3, "陌生人", 3, "2024-01-04 14:05:00")
	
	local netdevice = cpp.sql_istable("Netdevice")
	
	-- 删除之前的测试网络设备数据表
	local deviceData = cpp.sql_select("select * from Netdevice")
	-- print(deviceData,'------------------')
	if(netdevice == 1 and JSON:decode(deviceData)["count"] == 0) then
		-- print('********************************************',netdevice)
		cpp.sql_noselect('drop table Netdevice')
	end
	
	--网络设备 安岭星 IP音柱 -- 2024-01-24
	if(netdevice~=1) then
	-- print('--------------****************')
		cpp.sql_noselect('create table Netdevice(id INTEGER, code TEXT UNIQUE, name TEXT, channel TEXT, ip TEXT, desc TEXT, collection TEXT default "[]", createTime TEXT, params TEXT default "{}", primary key(id));')
		-- 插入IP音柱固定接口
		local collection = '[{"name":"IP音柱登录接口","request":{"method":"POST","header":[{"key":"","value":"","desc":""}],"url":"http://58.57.65.22:8080/v1/login","type":"body","mode":"raw","data":{"username":"qs1019","password":"123456"}}},{"name":"文字转语音播报接口","request":{"method":"POST","header":[{"key":"access_token","value":"df2fef8bbef3ac7e8f8db173eb824802","desc":""}],"url":"http://58.57.65.22:8080/v1/speech","type":"body","mode":"raw","data":{"device_codes":["80501455"],"text":"","vcn":"xiaoyan","speed":50,"volume":50,"rdn":"0","rcn":"0","reg":0,"sync":false,"queue":false,"loop":{"duration":600,"times":20,"gap":2},"prompt":false}}}]'
		local ipSoundParams = '{"url":"","vcn":"xiaoyan","speed":50,"volume":50,"rdn":"2","rcn":"0","reg":0,"sync":false,"queue":true,"loop":{"gap":2,"duration":180,"times":3},"prompt":false}'
		local sqltxtDevice = string.format("replace into Netdevice(id, code, name, channel, ip, desc, collection,createTime) values(1,'70308255','IP音柱','0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15','192.168.1.101','', \'%s\' ,'2024-02-27 09:50:00', \'%s\')",collection, ipSoundParams)
		cpp.sql_noselect(sqltxtDevice)
	else
		cpp.sql_select("select * from Netdevice")
	end
	
	--update web version
	-- cpp.sql_noselect("update System set webVer='24-0228' where id = 1;")
	
	CheckField('AlarmType', 'desc', 'TEXT')
	
	--update web version
	-- cpp.sql_noselect("update System set webVer='24-0326' where id = 1;")
	
	UpdateField("AlarmType", 'name', "'骑车未带头盔'", 37) --update alarmtype name by 2024-04-01
	
	-- 全局属性添加HDMI输出使能 default 关闭
	CheckField('ParamsSet', 'hdmiEnable', 'INTEGER', 0) -- add audioEnable to ParamsSet 2024-04-01
	
	--update web version
	-- cpp.sql_noselect("update System set webVer='24-0401' where id = 1;")
	
	-- 添加人脸识别报警模型 add model by 2024-04-03
	InsertModel(46, '人脸识别报警', 3, '人', 'Face recognize alarm', 'Face')
	cpp.sql_noselect('update AlarmType set display=0 where id = 46;')
	
	--update web version
	-- cpp.sql_noselect("update System set webVer='24-0407' where id = 1;")
	
	UpdateField("AlarmType", 'name', "'未穿戴工作服报警'", 3) --update alarmtype name by 2024-05-28
	
	--update web version
	-- cpp.sql_noselect("update System set webVer='24-0528' where id = 1;")
	
	-- 全局属性添加音柱播报方式 default 2 自动选择 way: 0 媒体URL 1 TTS文本播报 2 自动选择 3 自动选择 4 关闭（根据音频路径是否存在进行判断，存在则媒体URL，否则TTS） 
	CheckField('ParamsSet', 'soundWay', 'INTEGER', 4) -- add soundWay to ParamsSet 2024-07-10
	
	-- 音柱独立参数
	soundParams = {url="",vcn="xiaoyan",speed=50,volume=50,rdn="2",rcn="0",reg=0,sync=false,queue=true,loop={gap=2,duration=180,times=3},prompt=false}
	CheckField('Netdevice', 'params', 'TEXT', JSON:encode(soundParams)) -- add params to Netdevice 2024-07-15
	
	--update web version
	-- cpp.sql_noselect("update System set webVer='24-0716' where id = 1;")
	
	--update web version
	-- cpp.sql_noselect("update System set webVer='24-0802' where id = 1;")
	
	-- 用户表添加字段lastTime 最后登入时间
	CheckField('UserInfo','lastTime', 'INTEGER', 1723690607) -- add lastTime to UserInfo by 2024-08-15 defaukt 1723690607
	CheckField('UserInfo', 'token', 'TEXT') -- add token to UserInfo by 2024-08-15
	CheckField('UserInfo', 'type', 'INTEGER', 2) -- add type to UserInfo by 2024-08-15 default 2 1 管理员 2 普通用户
	UpdateField("UserInfo", 'type', 1, 1) -- update type by 2024-08-15
	
	--update web version
	-- cpp.sql_noselect("update System set webVer='24-0903' where id = 1;")
	
	-- add model by 2025-01-03
		InsertModel(47, '违规垂钓', 6, '人', 'Fishing', 'Human')
		InsertModel(48, '乱摆卖', 3, '物', 'Disorder selling', 'Things')
		InsertModel(49, '传送带异常', 3, '物', 'Conveyor belt', 'Things')
		InsertModel(50, '裸土覆盖', 3, '物', 'Bare soil', 'Things')
		InsertModel(51, '跑冒滴漏', 3, '物', 'Liquid out', 'Things')
		InsertModel(52, '石块检测', 3, '物', 'Rock', 'Things')
		InsertModel(53, '边坡检测', 3, '物', 'Slope crack', 'Things')
		InsertModel(54, '鸟类入侵', 3, '物', 'Bird invasion', 'Things')
		InsertModel(55, '动物入侵', 3, '物', 'Animal invasion', 'Things')
	
	--update web version
	-- cpp.sql_noselect("update System set webVer='25-0108' where id = 1;")
	--update web version
	-- cpp.sql_noselect("update System set webVer='25-0217' where id = 1;")
	
	-- 告警表添加报警原图字段 无需两条记录处理
	CheckField('Alertcap','imgPathOrigin', 'TEXT', '') -- add imgPathOrigin to Alertcap by 2025-02-28 defaukt ''
	--update web version
	-- cpp.sql_noselect("update System set webVer='25-0227' where id = 1;")
	--update web version
	-- cpp.sql_noselect("update System set webVer='25-0308' where id = 1;")
	-- 添加风险等级字段
	CheckField('Alertcap','riskLevel', 'INTEGER', 0) -- add riskLevel to Alertcap by 2025-05-20 defaukt 0
	--update web version
	-- cpp.sql_noselect("update System set webVer='25-0520' where id = 1;")
	-- cpp.sql_noselect("update System set webVer='25-0624' where id = 1;")
	-- cpp.sql_noselect("update System set webVer='25-0729' where id = 1;")
	-- cpp.sql_noselect("update System set webVer='25-0806' where id = 1;")
	-- cpp.sql_noselect("update System set webVer='25-0809' where id = 1;")
	-- 人形添加方向字段
	CheckField('Human', 'direction', 'TEXT', '') -- add direction to Human by 2025-09-08 default ''
	-- cpp.sql_noselect("update System set webVer='25-0908' where id = 1;")
	-- cpp.sql_noselect("update System set webVer='25-0925' where id = 1;")
	
	UpdateField("ParamsSet", 'soundWay', 4, 1) --update soundWay default 4 关闭 name by 2025-09-30
	
	cpp.sql_noselect("update System set webVer='25-1205' where id = 1;")

	-- 插入加油站场景数据 -- 2025-12-05
	InsertTableData("SceneConfig", {id=1,sceneName="加油站场景", config="{}"})
	-- 插入加油站场景数据 -- 2025-12-05
	InsertTableData("Scene", {id=1,sceneName="加油站场景", enName="GasStationScene", desc="加油站场景", display=1, enable=1, audio=1, audioFile=""})
end