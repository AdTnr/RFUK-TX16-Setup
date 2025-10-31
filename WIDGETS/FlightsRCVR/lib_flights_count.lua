local m_log, app_name, count_file_name = ...

local M = {}
M.m_log = m_log
M.app_name = app_name

local line_format = "%-18s,%-13s\n"
local countList = {}
function M.init()
end

function M.isFileExist()
    M.m_log.info("is_file_exist()")
    local hFile = io.open(count_file_name, "r")
    if hFile == nil then
        M.m_log.info("file not exist - %s", count_file_name)
        return false
    end
    io.close(hFile)
    M.m_log.info("file exist - %s", count_file_name)
    return true
end

local function trim(s)
    if s == nil then
        return nil
    end
    return (string.gsub(s, "^%s*(.-)%s*$", "%1"))
end

local function split(text)
    local cnt = 0
    local result = {}
    for val in string.gmatch(string.gsub(text, ",,", ", ,"), "([^,]+),?") do
        cnt = cnt + 1
        result[cnt] = val
    end
    -- M.m_log.info("split: #col: %d (%s)", cnt, text)
    -- M.m_log.info("split: #col: %d (1-%s, 2-%s)", cnt, result[1], result[2])
    return result, cnt
end

-- local function list_ordered_insert(lst, newEle)
--     -- sort
--     for i = 1, #lst, 1 do
--         -- remove duplication
--         --M.m_log.info("list_ordered_insert - %s ? %s",  newVal, lst[i] )
--         if newEle == lst[i] then
--             --M.table_print("list_ordered_insert - duplicated", lst)
--             return
--         end

--         if newEle.k < lst[i].k then
--             table.insert(lst, i, newEle)
--             --M.table_print("list_ordered_insert - inserted", lst)
--             return
--         end
--         --M.table_print("list_ordered_insert-loop", lst)
--     end
--     table.insert(lst, newEle)
--     --M.table_print("list_ordered_insert-inserted-to-end", lst)
-- end

-- local function table_print(prefix, tbl)
--     M.m_log.info(">>> table_print (%s)", prefix)
--     for i = 1, #tbl, 1 do
--         local val = tbl[i]
--         M.m_log.info(string.format("%d. %s: %s=%s", i, prefix, val.k, val.v))
--         -- if type(val) ~= "table" then
--         --     M.m_log.info(string.format("%d. %s: %s", i, prefix, val))
--         -- else
--         --     local t_val = val
--         --     M.m_log.info("-++++------------ %d %s", #val, type(t_val))
--         --     for j = 1, #t_val, 1 do
--         --         local val = t_val[j]
--         --          M.m_log.info(string.format("%d. %s: %s", i, prefix, val))
--         --     end
--         -- end
--     end
--     M.m_log.info("<<< table_print end (%s) ", prefix)
-- end


-- csv file read
-- format: model_name,flight_count
function M.fileRead()
    local hFile = io.open(count_file_name, "r")
    if not hFile then
        -- error("Could not open file " .. count_file_name)
        M.m_log.info("Could not open file " .. count_file_name)
        return {}
    end

    -- read Header
    local data1 = io.read(hFile, 2048)
    local index = string.find(data1, "\n")
    if index == nil then
        M.m_log.info("Index header could not be found, file: %s", M.idx_file_name)
        return
    end

    -- check that index file is correct version
    local api_ver = string.match(data1, "# api_ver=(%d*)")
    M.m_log.info("api_ver: %s", api_ver)
    if api_ver ~= "1" then
        M.m_log.info("api_ver of index files is not updated (api_ver=%d)", api_ver)
        return
    end

    -- get header line
    local headerLine = string.sub(data1, 1, index)
    M.m_log.info("indexRead: header: %s", headerLine)

    io.seek(hFile, index)
    local data2 = io.read(hFile, 2048 * 32)
    io.close(hFile)

    M.m_log.info("data2: %s", data2)

    countList = {}
    for line in string.gmatch(data2, "([^\n]+)\n") do
        if string.sub(line, 1, 1) ~= "#" then
            -- M.m_log.info("indexRead: index-line: %s", line)
            local values = split(line)

            local key = trim(values[1])
            local value = trim(values[2])
            -- if not a number, set to -1
            value = tonumber(value)
            if key and value then
                countList[key] = tonumber(value)
                -- list_ordered_insert(countList2, {k=key,v=value})
            end

            M.m_log.info("indexRead: key: %s, value: %s", key, value)
        else
            M.m_log.info("indexRead: comment: [%s]", line)
        end
    end

    -- table_print("countList2", countList2)

    -- -- Convert countList2 to an array of key-value pairs
    -- log("convert countList2 to an array of key-value pairs")
    -- local countArray = {}
    -- for _, v in ipairs(countList2) do
    --     table.insert(countArray, {model_name = v.k, flight_count = v.v})
    -- end

    -- -- Sort countArray based on the flight_count key in descending order
    -- table.sort(countArray, function(a, b) return a.model_name > b.model_name end)

    -- -- Print sorted countArray
    -- for _, v in ipairs(countArray) do
    --     M.m_log.info("-x-x-x- %s=%s", v.model_name, v.flight_count)
    -- end

    -- M.m_log.info("convert back to a key-value")
    -- countList = {}
    -- for _, e in ipairs(countList2) do
    --     -- M.m_log.info("countList******: countList[%s] = %s", e.k, e.v)
    --     countList[e.k] = e.v
    --     M.m_log.info("countList******: %s=%s (%s)(%s)", e.k, e.v, countList[e.k])
    -- end

    -- M.m_log.info("writing...")
    -- for _, e in ipairs(countList) do
    --     M.m_log.info("writing: %s=%s", e.k, e.v)
    -- end
    -- M.m_log.info("writing 2...")
    -- for i = 1, #countList, 1 do
    --     local val = countList[i]
    --     M.m_log.info(string.format("%d. %s: %s=%s", i, prefix, val.k, val.v))
    -- end
end

function M.fileSave()
    -- -- Save the updated content back to the CSV file
    hFile = io.open(count_file_name, "w")
    io.write(hFile, "model_name      ,flight_count\n")
    io.write(hFile, "# api_ver=1\n")
    for k, v in pairs(countList) do
        M.m_log.info("writing: %s-%s", k, v)
        io.write(hFile, string.format(line_format, k, v))
    end

    -- for _, e in ipairs(countList) do
    --     M.m_log.info("writing: %s-%s", e.k, e.v)
    --     io.write(hFile, string.format(line_format, e.k, e.v))
    -- end

    io.close(hFile)
end


-- Increase the flight_count in the second line
function M.setValue(key, newVal)
    M.fileRead()
    countList[key] = newVal
    M.fileSave(countList)
end

function M.getValue(key)
    -- M.m_log.info("------------- getFlightInfoByKey start")
    local val = countList[key] or 7
    return val
end

return M

