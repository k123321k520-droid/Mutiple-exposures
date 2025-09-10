
function stacked_images = load_imgs(folder_path)
% LOAD_IMGS 读取指定文件夹中的所有单通道TIF文件并堆叠到一个数组
%   stacked_images = load_imgs(folder_path)
%   输入: folder_path - 包含TIF文件的文件夹路径
%   输出: stacked_images - 堆叠后的三维数组 [高度, 宽度, 图像数量]

% 验证输入参数
if nargin < 1
    error('请提供文件夹路径作为输入参数');
end

% 检查文件夹是否存在
if ~isfolder(folder_path)
    error('指定的文件夹不存在: %s', folder_path);
end

% 获取文件夹中所有TIF文件
tif_files = dir(fullfile(folder_path, '*.tif'));

% 检查是否有TIF文件
if isempty(tif_files)
    warning('文件夹中未找到TIF文件: %s', folder_path);
    stacked_images = [];
    return;
end

% 读取第一个图像以确定尺寸和类型
first_file = fullfile(folder_path, tif_files(1).name);
first_img = imread(first_file);

% 验证是否为单通道图像
if ndims(first_img) > 2 && size(first_img, 3) > 1
    error('第一个图像不是单通道图像，请确保所有图像均为单通道');
end

img_size = size(first_img);
img_class = class(first_img);

% 预分配输出数组 [高度, 宽度, 图像数量]
stacked_images = zeros([img_size, length(tif_files)], img_class);

% 存储第一个图像
stacked_images(:,:,1) = first_img;

% 循环读取剩余的TIF文件
for i = 2:length(tif_files)
    file_path = fullfile(folder_path, tif_files(i).name);
    
    try
        img = imread(file_path);
        
        % 验证是否为单通道图像
        if ndims(img) > 2 && size(img, 3) > 1
            warning('文件 %s 不是单通道图像，已跳过', tif_files(i).name);
            continue;
        end
        
        % 验证图像尺寸是否一致
        if ~isequal(size(img), img_size)
            warning('文件 %s 的尺寸与第一个图像不一致，已跳过', tif_files(i).name);
            continue;
        end
        
        % 存储到堆叠数组
        stacked_images(:,:,i) = img;
        
        % 显示进度
        fprintf('(%d/%d) 已读取并堆叠文件: %s\n', i, length(tif_files), tif_files(i).name);
        
    catch e
        warning('读取文件 %s 时出错: %s', tif_files(i).name, e.message);
    end
end

% 显示总结信息
valid_count = sum(~all(all(stacked_images == 0)));
fprintf('共成功堆叠 %d 个单通道TIF文件\n', valid_count);
end 
   