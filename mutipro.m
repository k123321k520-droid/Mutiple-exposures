%% 偏振图像路径，堆叠数据
filepath = 'D:\Multiple exposures\theta&phi\data\rect-t30-2';
imgs = load_imgs(filepath);
numChannels = size(imgs, 3);
[Aops, Dops, I] = deal(ones(size(imgs),'double'));

% 获取偏振信息
for i = 1:numChannels
    [polar, Stokes, DoP, Aop] = demosaic_polar(imgs(:,:,i));
    [Aops(:,:,i), Dops(:,:,i), I(:, :, i)] = deal(Aop, DoP, Stokes(:,:,1));
    
end

%% 不同组成方法
%选择方法
Select = 'f';

switch Select
    
    case 'f'
    %四分位点法
        I = quantile(I/8, [0.25,0.5,0.75], 3);
        [q_AoP, q_Dop] = deal(quantile(Aops, [0.25,0.5,0.75], 3), quantile(Dops, [0.25,0.5,0.75], 3));
    
    case 'p'
    %PCA主成分分析法
    % 对每个空间坐标（x,y）单独分析其多通道特征
    % 将3D数据重塑为2D矩阵
        [m, n, k] = size(I);
        I_reshaped = reshape(I, m*n, k)/8;
        A_reshaped = reshape(Aops, m*n, k);
        D_reshaped = reshape(Dops, m*n, k);
        
        % 标准化
        I_norm = zscore(I_reshaped);
        A_norm = zscore(A_reshaped);
        D_norm = zscore(D_reshaped);
        
        % 对整个数据集执行PCA
        [~, score_I] = pca(I_norm, 'NumComponents', 1);
        [~, score_A] = pca(A_norm, 'NumComponents', 1);
        [~, score_D] = pca(D_norm, 'NumComponents', 1);
        
        % 重塑回原始尺寸,按主成分方向投影
        I_pca = reshape(score_I, m, n);
        A_pca = reshape(score_A, m, n);
        D_pca = reshape(score_D, m, n);
        
        % 创建三维输出
        q_AoP = cat(3, zeros(m,n), A_pca, zeros(m,n));
        q_Dop = cat(3, zeros(m,n), D_pca, zeros(m,n));
        
        % 放缩I
        min_val = min(I_pca(:));
        max_val = max(I_pca(:));
        I_scaled = (I_pca - min_val) / (max_val - min_val);
        I = I_scaled;

    %todo

end

%% 可视化
%展示
fig1 = figure;
switch Select
    case 'f'
        subplot(1, 2, 1);
        plot_polar(q_AoP(:,:,2), '平均偏振角图像-四分位');
        subplot(1, 2, 2);
        plot_polar(q_Dop(:,:,2), '平均偏振度图像-四分位');
        exportgraphics(fig1, fullfile(filepath, 'dop&aop_four.png'), 'Resolution', 300);
        imwrite(uint8(I),fullfile(filepath, 'Iun_four.png'))

    case 'p'
        subplot(1, 2, 1);
        plot_polar(q_AoP(:,:,2), '平均偏振角图像-PCA');
        subplot(1, 2, 2);
        plot_polar(q_Dop(:,:,2), '平均偏振度图像-PCA');
        exportgraphics(fig1, fullfile(filepath, 'dop&aop_pca.png'), 'Resolution', 300);
        imwrite(I,fullfile(filepath, 'Iun_pca.png'))
end    

close(gcf);
