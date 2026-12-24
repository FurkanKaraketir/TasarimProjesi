function cfg=wp5_scene(root,app,R)
api=roadrunnerAPI(app);
newScene(app);
p=R(1).p;
cfg.dt=p.dt;
cfg.laneY=-1.75;
cfg.startX=ceil(50+p.L/2-min(arrayfun(@(r)min(r.x,[],'all'),R)));
cfg.length=ceil((cfg.startX+max(arrayfun(@(r)max(r.x,[],'all'),R))+p.L/2+80)/10)*10;
road=api.Scene.addLineArcRoad([0 0;cfg.length 0]);
lane=road.ReferenceLane.addLaneToRight();
lane.TravelDirection="forward";
lane.Material=api.Project.getAsset("Materials/Asphalt1.rrmtl","Material");
white=api.Project.getAsset("Markings/SolidSingleWhite.rrlms","LaneMarkingStyle");
left=road.ReferenceLane.LaneMarkingProfile.Spans(1);
left.LaneMarkingStyle=white;
right=lane.LaneMarkingProfile.Spans(1);
right.LaneMarkingStyle=white;
grass=api.Project.getAsset("Materials/Grass1.rrmtl","Material");
for side=[-1 1]
    if side==1, edge=road.ReferenceLane.addLaneToLeft(); else, edge=lane.addLaneToRight(); end
    edge.LaneType="shoulder";
    edge.Material=api.Project.getAsset("Materials/Asphalt4.rrmtl","Material");
    for k=1:2
        node=edge.WidthProfile.Nodes(k); node.StartWidth=1; node.EndWidth=1;
    end
    if side==1, verge=edge.addLaneToLeft();else,verge=edge.addLaneToRight();end
    verge.LaneType="none";verge.Material=grass;
    for k=1:2
        node=verge.WidthProfile.Nodes(k);node.StartWidth=200;node.EndWidth=200;
    end
end
saveScene(app,"Highway.rrscene");
v=api.Project.getAsset("Vehicles/Sedan.fbx","VehicleAsset");
format long g;disp(v.Size);
disp(v);disp(v.CollisionBox)
cfg.forward=v.ForwardOffset; cfg.lateral=v.LateralOffset;
cfg.origin=cfg.startX-cfg.forward;
cfg.width=v.Size(1);
assert(abs(v.Size(2)-p.L)<1e-5)
save(fullfile(root,'results','geometry.mat'),'cfg');
end


