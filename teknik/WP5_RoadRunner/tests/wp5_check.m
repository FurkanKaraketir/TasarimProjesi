function [A,E]=wp5_check(root,r,D,cfg,n,T)
% Reference and actor log are independent. Never shift timestamps.
id=1:n;
ii=find(r.t<=T+1e-8);
t=r.t(ii);
assert(numel(D.t)==numel(t) && max(abs(t-D.t))<1e-7,"Missing or shifted RR samples");
x=r.x(ii,id); v=r.v(ii,id);
E=hypot(D.x-x,D.y);
assert(all(isfinite([E D.v D.heading]),'all'));
assert(all(D.X+cfg.forward>r.p.L/2 & D.X+cfg.forward<cfg.length-r.p.L/2,'all'));
assert(max(abs(D.y),[],'all')+cfg.width/2<1.75 && min(D.heading,[],'all')>.9999)
assert(min(diff(D.x),[],'all')>=-1e-7 && min(D.v,[],'all')>=-1e-7,'Reverse motion');
if n>1
    assert(all(-diff(D.x,1,2)>r.p.L,'all'),'Vehicle overlap');
end
gap=[NaN min(r.d(ii,:),[],1)];
err=[NaN max(abs(r.e(ii,:)),[],1)];
tag=r.tag;
if n~=4,tag=tag+"_"+n;end
A=table();
for j=id
    mx=max(E(:,j)); rmsE=sqrt(mean(E(:,j).^2));
    status="FAIL";if mx<.1,status="PASS";end
    veh="Vehicle_"+(j-1);
    A=[A;table(extractBefore(r.tag,"_"),extractAfter(r.tag,"_"),veh,mx,rmsE,...
        gap(j),err(j),status,'VariableNames',{'Scenario','Control','Actor','Max_m','RMS_m','MinGap_m','PeakSpacingError_m','Acceptance'})]; %#ok<AGROW>
    B=table(t,x(:,j),D.t,D.X(:,j),D.Y(:,j),D.x(:,j),E(:,j),v(:,j),D.v(:,j),...
        'VariableNames',{'SL_s','SL_m','RR_s','RR_worldX_m','RR_worldY_m','RR_center_m','AbsError_m','SL_mps','RR_mps'});
    writetable(B,fullfile(root,"results",tag+"_"+veh+".csv"));
end
disp(A);
writetable(A,fullfile(root,'results',tag+'_summary.csv'));
end
