function summary=wp5_audit(root,R)
summary=table();
A=table();
for k=1:4
    r=R(k);
    raw=load(fullfile(root,"results",r.tag+"_raw.mat"),"q","o");
    load(fullfile(root,"results",r.tag+"_live.mat"),"D","cfg")
    rows=wp5_check(root,r,D,cfg,4,r.p.T_stop);
    A=[A;rows]; %#ok<AGROW>
    % Derive physical gaps and controller errors independently from the RR log.
    d=-diff(D.x,1,2)-r.p.L;
    e=d-r.p.d0-r.p.h*D.v(:,2:4);
    maxerr=@(x) max(abs(x),[],'all');
    smallest=@(x) min(x,[],'all');
    val=[numel(D.t) cfg.length min(r.v,[],'all') maxerr(r.e) smallest(r.d) ...
        maxerr(e) smallest(d) maxerr(D.v-r.v) maxerr(d-r.d) maxerr(e-r.e) ...
        maxerr(raw.q.e_log) smallest(raw.q.d_log) maxerr(raw.q.x_log-r.x) ...
        smallest(raw.o.v_log) maxerr(raw.o.e_log) smallest(raw.o.d_log)];
    names=["Samples","Road_m","MinSpeed","SL_PeakError","SL_MinGap","RR_PeakError","RR_MinGap",...
        "DeltaSpeed","DeltaGap","DeltaError","ReplicaPeak","ReplicaMinGap","ReplicaPositionDelta",...
        "RawMinSpeed","RawPeak","RawMinGap"];
    z=array2table(val,'VariableNames',names);z.Run=r.tag;
    summary=[summary;movevars(z,"Run","Before",1)]; %#ok<AGROW>
    assert(isequal(r.x(1,:),[0 r.p.p0]));
    assert(all(abs(r.t-(0:r.p.dt:r.p.T_stop)')<1e-8));
    assert(all(isfinite([r.x r.v r.a r.d r.e]),'all'));
    assert(maxerr(-diff(r.x,1,2)-r.p.L-r.d)<1e-8);
    assert(maxerr(r.d-r.p.d0-r.p.h*r.v(:,2:4)-r.e)<1e-8);
    if mod(k,2)==0
        assert(isequal(r.p.lider_ivme,R(k-1).p.lider_ivme));
        assert(maxerr(r.x(:,1)-R(k-1).x(:,1))<1e-8);
    end
end
disp(summary);
writetable(summary,fullfile(root,"results","consistency.csv"));
writetable(A,fullfile(root,"results","validation.csv"));
writetable(A,fullfile(root,"results","validation.xlsx"));
assert(all(A.Acceptance=="PASS"));
end
