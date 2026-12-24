function run_WP5(rebuild,indices,smoke,record)
arguments
    rebuild = true
    indices = 1:4
    smoke = true
    record = true
end
root=string(fileparts(mfilename('fullpath')));
before=pwd;oldpath=path;
restore=onCleanup(@()resetPaths(before,oldpath));
cd(root);addpath scripts tests models
assert(strcmp(version('-release'),'2026a'));
for f=["MATLAB","SIMULINK","Control_Toolbox","Automated_Driving_Toolbox"]
    assert(license('test',char(f)),"Unavailable: "+f);
end
if rebuild
    R=wp5_base(root);
    R=wp5_stop(root,R);
else
    load results/reference.mat R
end
install=string(getenv('WP5_RR_BIN'));
if install=="",install="C:\Program Files\RoadRunner R2026a\bin\win64";end
app=roadrunner(fullfile(root,"scenes","WP5"),InstallationFolder=install,NoDesktop=true);
clean=onCleanup(@()close(app));
disp(app);assert(startsWith(string(app.Version),"R2026a"));
cfg=wp5_scene(root,app,R);
if smoke
    for n=[1 2]
        D=wp5_live(root,app,cfg,R(1),n,1);
        A=wp5_check(root,R(1),D,cfg,n,1);
        assert(all(A.Acceptance=="PASS"));
        releaseModels(R(1),n);
    end
end
A=table();exported=true;
for k=indices
    r=R(k);
    D=wp5_live(root,app,cfg,r,4,r.p.T_stop);
    releaseModels(r,4);
    B=wp5_check(root,r,D,cfg,4,r.p.T_stop);
    A=[A; B]; %#ok<AGROW>
    writetable(A,fullfile(root,'results','campaign.csv'));
    if record
        try
            wp5_export(root,app,r);
        catch err
            exported=false;
            warning('%s',getReport(err));
        end
    end
end
saveProject(app);
clear clean
if height(A)==16
    wp5_audit(root,R);
end
wp5_figures(root,R);
if record && ~exported,error('Video export incomplete. See diagnostics.');end
if record && height(A)==16
    wp5_video(root,R);
end
assert(all(A.Acceptance=="PASS"));
end
function releaseModels(r,n)
for j=0:n-1
    name="RR_"+r.tag+"_V"+j;
    if bdIsLoaded(name),close_system(name,0);end
end
end
function resetPaths(folder,p)
cd(folder);path(p);
end
