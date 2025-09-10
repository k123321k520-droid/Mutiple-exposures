% 定义绘图函数，参数为数据和标题
function plot_polar(data, plot_title)
    mesh(data);          % 绘制网格图
    axis ij;             % 翻转坐标系（原点在左上角）
    axis equal;          % 等比例显示坐标轴
    view(0, 90);         % 设置视角（正上方俯视）
    axis off;            % 隐藏坐标轴
    title(plot_title);   % 设置标题
end


