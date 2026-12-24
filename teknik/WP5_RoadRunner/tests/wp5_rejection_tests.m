function wp5_rejection_tests(root)
% Negative tests use disposable copies of measured data in an isolated folder.
load(fullfile(root,"results","reference.mat"),"R");
load(fullfile(root,"results","S2_ACC_live.mat"),"D","cfg");
scratch=string(tempname);mkdir(scratch);mkdir(fullfile(scratch,"results"));
r=R(1);
late=D;late.t=late.t+.01;
mustReject(scratch,r,late,cfg,"Missing or shifted");
early=D;early.t=early.t(1:end-1);
mustReject(scratch,r,early,cfg,"Missing or shifted");
wrong=D;wrong.x=wrong.x(:,[2 1 3 4]);
mustReject(scratch,r,wrong,cfg,"Vehicle overlap");
back=D;back.x(3,1)=back.x(2,1)-.01;
mustReject(scratch,r,back,cfg,"Reverse motion");
bad=D;bad.x(:,1)=bad.x(:,1)+.101;
result=wp5_check(scratch,r,bad,cfg,4,40);
assert(result.Acceptance(1)=="FAIL");
disp('Rejected time shift, missing endpoint, swapped IDs, reverse motion and 0.101 m error.');
end
function mustReject(root,r,d,cfg,msg)
try
    wp5_check(root,r,d,cfg,4,40);
catch ex
    assert(contains(ex.message,msg),ex.message);
    return
end
error('Fault not detected: %s',msg);
end
