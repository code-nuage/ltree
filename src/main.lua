local lfs = require("lfs")
local colorize = require("colorize")

local function expand_home(path)
    if path:sub(1,1) == "~" then
        local home = os.getenv("HOME") or os.getenv("USERPROFILE") or ""
        return home .. path:sub(2)
    end
    return path
end

local function normalize_path(path)
    path = expand_home(path)
    if path:sub(1,1) == "/" then
        local parts = {}
        for part in path:gmatch("[^/]+") do
            if part == ".." then
                table.remove(parts)
            elseif part ~= "." then
                table.insert(parts, part)
            end
        end
        return "/" .. table.concat(parts, "/")
    else
        return normalize_path(lfs.currentdir() .. "/" .. path)
    end
end

local function get_tree(path, prefix)
    prefix = prefix or ""
    local entries = {}

    for file in lfs.dir(path) do
        if not file:match("^%.") then
            table.insert(entries, file)
        end
    end

    table.sort(entries)

    for i, file in ipairs(entries) do
        local fullpath = path .. "/" .. file
        local attr = lfs.attributes(fullpath)
        local is_last = (i == #entries)
        local branch = is_last and "└── " or "├── "

        if attr and attr.mode == "directory" then
            print(prefix .. branch .. colorize.colorize(file, colorize.BLUE, colorize.BOLD) .. "/")
            local new_prefix = prefix .. (is_last and "    " or "│   ")
            local ok, err = pcall(get_tree, fullpath, new_prefix)
        elseif attr then
            print(prefix .. branch .. file)
        else
            print(prefix .. branch .. colorize.colorize("[Can't list file]", colorize.RED))
        end
    end
end

local function print_tree(args)
    local current_directory = args or "."
    local absolute_path = normalize_path(current_directory)

    print(colorize.colorize(absolute_path, colorize.CYAN, colorize.BOLD))
    get_tree(absolute_path)
end

return print_tree