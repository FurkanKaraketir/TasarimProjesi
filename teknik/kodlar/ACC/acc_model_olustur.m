function acc_model_olustur(model, klasor)
%ACC_MODEL_OLUSTUR  ACC_konvoy.slx modelini sıfırdan kurar (ACC_yonetim.m, .slx yoksa çağırır).
% acc_model_olustur                 -> bu klasöre ACC_konvoy.slx
% acc_model_olustur(model, klasor)  -> başka ad veya klasör (doğrulama için)
% Asıl iş: ../konvoy_model_olustur.m
if nargin < 1 || isempty(model), model = 'ACC_konvoy'; end
if nargin < 2, klasor = fileparts(mfilename('fullpath')); end
addpath(fullfile(fileparts(mfilename('fullpath')), '..'));
konvoy_model_olustur(model, klasor, false);
end
