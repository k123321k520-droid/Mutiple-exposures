function [polar,Stokes,DoP,AoP] = demosaic_polar(img)
% DEMOSAIC_POLAR 对偏振马赛克图像进行解码
% 输入:
%   img - 偏振马赛克图像 (H×W)
% 输出:
%   Stokes - 斯托克斯参数 [I, Q, U] (H/2×W/2×3)
%   DoLP - 线偏振度 (H/2×W/2)
%   AoP - 偏振角 (H/2×W/2)，单位：弧度
% 提取四个偏振方向的子图像（假设Bayer模式：I0=0°, I45=45°, I90=90°, I135=135°）
I0_I90 = demosaic(img, 'bggr');
I45_I135 = demosaic(img, 'grbg');
I0 = I0_I90(:,:,3);    % 0° 偏振分量
I45 = I45_I135(:,:,3);    % 45° 偏振分量
I90 = I0_I90(:,:,1);    % 90° 偏振分量
I135 = I45_I135(:,:,1);   % 135° 偏振分量
% 转换为双精度浮点数进行计算
I0 = double(I0);
I45 = double(I45);
I90 = double(I90);
I135 = double(I135);
polar = cat(3, I0, I45, I90,I135);
% 计算斯托克斯参数
I = (I0+I90+I45+I135) / 2;             % 总光强
Q = I0 - I90;                   % 水平-垂直方向的线偏振分量
U = I45 - I135;                 % 45°-135°方向的线偏振分量
% 组合斯托克斯参数
Stokes = cat(3, I, Q, U);

DoP = sqrt(Q.^2 + U.^2) ./ I;
DoP = min(max(DoP, 0), 0.4);    % 限制在[0,1]范围内
% 计算偏振角 (AoP)
AoP = 0.5 * atan2(U, Q);        % 范围：[-π/2, π/2]
end