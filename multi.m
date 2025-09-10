%偏振图像路径
filepath='D:\Multiple exposures\theta&phi\data\circle-1-2';
imgs=load_imgs(filepath);
numChannels = size(imgs, 3);
Aops=ones(size(imgs));
Dops=ones(size(imgs));
I=ones(size(imgs));
for i = 1:numChannels
[polar,Stokes,DoP,AoP]=demosaic_polar(imgs(:,:,i));
Aops(:,:,i)=AoP;
Dops(:,:,i)=DoP;
I(:,:,i)=Stokes(:,:,1);
%     figure;
%     imshow(DoP,[]);
end
%可视化
I=mean(I/8,3);
imwrite(uint8(I),'Iun.png')
%取点
q_AoP = quantile(Aops, [0.25,0.5,0.75], 3);
q_Dop = quantile(Dops, [0.25,0.5,0.75], 3);
%测试不同曝光次数策略
figure1 = figure;
mesh(q_AoP(:,:,2));
axis ij; axis equal;
view(0, 90);
axis off;
title('平均偏振角图像');
saveas(gcf, fullfile(filepath, 'Average_Angle.png'));
close(gcf);

figure2 = figure;
mesh(q_Dop(:,:,2));
axis ij; axis equal;
view(0, 90);
axis off;
title('平均偏振度图像');
saveas(gcf, fullfile(filepath, 'Average_Degree.png'));
close(gcf);

%todo save_vis_img