%% A* 算法 罗马尼亚地图 Arad -> Bucharest
%% 【R2024b 终极稳定版】—— 无复杂数据结构，纯新手友好
clear; clc; close all;

%% ================= 1. 定义基础数据 =================
% 1.1 城市名称列表（用字符串数组，避免字符单元格混乱）
cities = [
    "Arad", "Zerind", "Oradea", "Timisoara", "Lugoj", "Mehadia", "Drobeta", ...
    "Craiova", "Sibiu", "Rimnicu Vilcea", "Fagaras", "Pitesti", "Bucharest", ...
    "Giurgiu", "Urziceni", "Hirsova", "Eforie", "Vaslui", "Iasi", "Neamt"
];

% 1.2 连通性数据 (城市索引1, 城市索引2, 距离)
% 这里直接用数字索引对应上面的 cities 数组，避免字符串比较问题
graph = [
    1,  2,  75;     % Arad - Zerind
    1,  4,  118;    % Arad - Timisoara
    1,  9,  140;    % Arad - Sibiu
    2,  3,  71;     % Zerind - Oradea
    3,  9,  151;    % Oradea - Sibiu
    4,  5,  111;    % Timisoara - Lugoj
    5,  6,  70;     % Lugoj - Mehadia
    6,  7,  75;     % Mehadia - Drobeta
    7,  8,  120;    % Drobeta - Craiova
    9,  11, 99;     % Sibiu - Fagaras
    9,  10, 80;     % Sibiu - Rimnicu Vilcea
    10, 8,  146;    % Rimnicu Vilcea - Craiova
    10, 12, 97;     % Rimnicu Vilcea - Pitesti
    8,  12, 138;    % Craiova - Pitesti
    11, 13, 211;    % Fagaras - Bucharest
    12, 13, 101;    % Pitesti - Bucharest
    13, 14, 90;     % Bucharest - Giurgiu
    13, 15, 85;     % Bucharest - Urziceni
    15, 16, 98;     % Urziceni - Hirsova
    15, 18, 142;    % Urziceni - Vaslui
    16, 17, 86;     % Hirsova - Eforie
    18, 19, 92;     % Vaslui - Iasi
    19, 20, 87      % Iasi - Neamt
];

% 1.3 启发式 H 值 (对应 cities 数组的顺序)
% Arad, Bucharest, Craiova, Drobeta, Eforie, Fagaras, Giurgiu, Hirsova, Iasi, Lugoj, Mehadia, Neamt, Oradea, Pitesti, Rimnicu Vilcea, Sibiu, Timisoara, Urziceni, Vaslui, Zerind
h = [
    366, 0,  160, 242, 161, 178, 77,  151, 226, 244, ...
    241, 234, 380, 98,  193, 253, 329, 80,  199, 374
];

%% ================= 2. A* 算法核心 =================
% 设定起点和终点（输入名称即可）
start_city = "Arad";
goal_city = "Bucharest";

% 转换为索引
start = find(cities == start_city);
goal = find(cities == goal_city);

% 初始化数组 (g:实际代价, f:总代价, parent:父节点索引)
g = inf(1, length(cities)); 
f = inf(1, length(cities));
parent = zeros(1, length(cities)); 
openList = false(1, length(cities)); 
closedList = false(1, length(cities)); 

% 起点初始化
g(start) = 0;
f(start) = h(start);
openList(start) = true;
found = false;

while ~isempty(find(openList, 1))
    % 核心步骤：在 OpenList 中找 F 值最小的节点
    % 这里直接用 MATLAB 内置的 min 函数，非常稳定
    f_in_open = f;
    f_in_open(~openList) = inf; % 只看 OpenList 里的
    [~, current] = min(f_in_open); % 拿到当前节点索引
    
    % 到达终点，退出循环
    if current == goal
        found = true;
        break;
    end
    
    % 移入关闭列表
    openList(current) = false;
    closedList(current) = true;
    
    % 遍历所有邻居
    % 找出所有与 current 相连的边
    neighbors = graph(graph(:,1)==current | graph(:,2)==current, :);
    
    for i = 1:size(neighbors, 1)
        % 获取邻居节点索引
        if neighbors(i,1) == current
            neighbor = neighbors(i,2);
        else
            neighbor = neighbors(i,1);
        end
        
        cost = neighbors(i,3);
        
        % 跳过已在关闭列表的节点
        if closedList(neighbor)
            continue;
        end
        
        % 计算新的代价
        tentative_g = g(current) + cost;
        
        % 如果不在开放列表，或者新路径更优
        if ~openList(neighbor) || tentative_g < g(neighbor)
            % 更新路径
            parent(neighbor) = current;
            g(neighbor) = tentative_g;
            f(neighbor) = g(neighbor) + h(neighbor);
            
            % 加入开放列表
            if ~openList(neighbor)
                openList(neighbor) = true;
            end
        end
    end
end

%% ================= 3. 回溯路径 =================
path = [];
if found
    current = goal;
    while current ~= start
        path = [current, path]; % 反向拼接
        current = parent(current);
    end
    path = [start, path]; % 加上起点
end

%% ================= 4. 输出结果 =================
fprintf('===== A* 算法运行成功！=====\n');
fprintf('起点: %s\n', start_city);
fprintf('终点: %s\n', goal_city);
fprintf('最优路径: ');

% 打印路径
for i = 1:length(path)
    fprintf('%s', cities(path(i)));
    if i < length(path)
        fprintf(' -> ');
    end
end
fprintf('\n总距离: %d km\n', g(goal));