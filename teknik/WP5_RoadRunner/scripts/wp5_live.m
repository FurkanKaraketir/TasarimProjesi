function D=wp5_live(root,app,cfg,r,n,T)
api=roadrunnerAPI(app);
newScenario(app);
v=api.Project.getAsset("Vehicles/Sedan.fbx","VehicleAsset");
assert(abs(v.Size(2)-r.p.L)<1e-5)
name=r.tag+"_"+n;
if n==4, name=r.tag;end
for j=1:n
    w=cfg;w.startX=cfg.origin;w.laneY=cfg.laneY+cfg.lateral;
    model=wp5_writer(root,r,j,w);
    path="Behaviors/"+model+".rrbehavior";
    if isfile(fullfile(root,"scenes","WP5","Assets",path+".rrmeta"))
        b=api.Project.getAsset(path,"BehaviorAsset");
    else
        b=api.Project.createAsset(path,"BehaviorAsset");
    end
    plat=b.setPlatform("SimulinkPlatform");
    plat.FileName=fullfile(root,"models",model+".slx");
    u=api.Scenario.addActor(v,[w.startX+r.x(1,j) w.laneY 0]);
    assert(u.ActorID==j)
    u.Name="Vehicle_"+(j-1);
    if j==1,u.Color=[1 .12 .02 1];else,u.Color=[.03 .34 .85 1];end
    u.InitialPoint.Speed=r.p.v0;
    u.InitialPoint.HasSpeed=true;
    u.BehaviorAsset=b;
end
phase=api.Scenario.PhaseLogic.RootPhase;
disp(phase);disp(phase.EndCondition);
limit=phase.setEndCondition("SimulationTimeCondition");
limit.Time=T;
disp(phase.EndCondition);
saveProject(app);
saveScenario(app,name+".rrscenario");
saveProject(app);
simRR=createSimulation(app);
set(simRR,'StepSize',cfg.dt);
set(simRR,'MaxSimulationTime',T);
set(simRR,'Logging','on');
fprintf('Starting %s\n',name)
set(simRR,'SimulationCommand','Start');
timer=tic;
while any(string(get(simRR,'SimulationStatus'))==["Running","Starting","Initializing"])
    pause(.15);
    if toc(timer)>600,set(simRR,'SimulationCommand','Stop');error('Timeout');end
end
L=get(simRR,'SimulationLog');
diag=get(L,'Diagnostics');
if ~isempty(diag)
    disp(diag(1));
    save(fullfile(root,'results',name+'_diagnostics.mat'),'diag');
end
disp(get(L,'ActorIDs'));
if n==4
    try
    dest=string(tempname(fullfile(root,"results")));
    save(simRR,"SimulationLog",dest);
    movefile(dest+".rrsimlog",fullfile(root,"results",name+".rrsimlog"),'f');
    catch ex
        warning('%s',ex.message)
    end
end
D=struct;
for j=1:n
    P=get(L,'Pose','ActorID',j);
    V=get(L,'Velocity','ActorID',j);
    t=reshape([P.Time],[],1);
    assert(~isempty(t)&&isequal(t,reshape([V.Time],[],1)))
    if j==1,D.t=t;else,assert(isequal(D.t,t));end
    D.X(:,j)=arrayfun(@(p)p.Pose(1,4),P(:));
    D.Y(:,j)=arrayfun(@(p)p.Pose(2,4),P(:));
    D.v(:,j)=arrayfun(@(p)p.Velocity(1),V(:));
    D.heading(:,j)=arrayfun(@(p)p.Pose(1,2),P(:));
end
D.x=D.X-cfg.origin;
D.y=D.Y-cfg.lateral-cfg.laneY;
save(fullfile(root,'results',name+'_live.mat'),'D','diag','cfg');
samples=[D.t D.x D.v];disp(samples(1:min(end,4),:))
disp(D.t(end))
end


