function cacc_model_olustur(model, klasor)
%CACC_MODEL_OLUSTUR  CACC_konvoy.slx modelini sıfırdan kurar (CACC_yonetim.m, .slx yoksa çağırır).
% cacc_model_olustur                 -> bu klasöre CACC_konvoy.slx
% cacc_model_olustur(model, klasor)  -> başka ad veya klasör (doğrulama için)
% Asıl iş: ../konvoy_model_olustur.m
if nargin < 1 || isempty(model), model = 'CACC_konvoy'; end
if nargin < 2, klasor = fileparts(mfilename('fullpath')); end
addpath(fullfile(fileparts(mfilename('fullpath')), '..'));
konvoy_model_olustur(model, klasor, true);
end
