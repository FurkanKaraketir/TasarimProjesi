function wp5_reopen(root)
% Test persistence in a fresh RoadRunner process after run_WP5 has closed.
install=string(getenv('WP5_RR_BIN'));
if install=="",install="C:\Program Files\RoadRunner R2026a\bin\win64";end
app=roadrunner(fullfile(root,"scenes","WP5"),InstallationFolder=install,NoDesktop=true);
cleanup=onCleanup(@()close(app));
api=roadrunnerAPI(app);
load(fullfile(root,"results","reference.mat"),"R");
for r=R
    openScenario(app,r.tag+".rrscenario");
    assert(api.Scenario.PhaseLogic.RootPhase.EndCondition.Time==r.p.T_stop);
    acts=api.Scenario.Actors;
    assert(numel(acts)==4);
    for a=1:4
        u=acts(a);
        idx=double(u.ActorID)-1;
        assert(u.Name=="Vehicle_"+idx)
        [~,m,ext]=fileparts(u.BehaviorAsset.Platform.FileName);
        assert(m=="RR_"+r.tag+"_V"+idx && ext==".slx");
        file=fullfile(root,"models",m+ext);
        assert(isfile(file));
        assert(strcmp(Simulink.MDLInfo(file).ReleaseName,'R2026a'));
        assert(abs(u.ActorAsset.Size(2)-r.p.L)<1e-5);
    end
    fprintf('Reopened %s, four R2026a behavior models, %.0f s\n',r.tag,r.p.T_stop);
end
end
