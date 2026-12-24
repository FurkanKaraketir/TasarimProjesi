function model=wp5_writer(root,r,actor,cfg)
% Adapter derived from the team's local konvoy_modelleri.m.
model="RR_"+r.tag+"_V"+(actor-1);
file=fullfile(root,"models",model+".slx");
assert(~bdIsLoaded(model),'Close existing WP5 actor models before rebuilding.');
copyfile(fullfile(root,"models",r.name+".slx"),file,'f');
load_system(file);
cleanup=onCleanup(@()close_system(model,0));
addRoadRunnerOutput(model,actor,cfg);
save_system(model);
end

function addRoadRunnerOutput(model,actor,cfg)
lib = "roadrunnerscenario";
load_system(lib);
add_block(lib + "/RoadRunner Scenario", model + "/RoadRunner Scenario", ...
    'Position', [1480 55 1595 100], 'SampleTime', num2str(cfg.dt), ...
    'ActorIDLinkedToModel', num2str(actor), 'OpenRoadRunnerAtSimulationStart', 'off');
writer = add_block(lib + "/RoadRunner Scenario" + newline + "Writer", ...
    model + "/RoadRunner Writer", 'TopicType', 'Actor Pose', ...
    'Position', [2190 170 2310 230]);
pose = add_block('simulink/User-Defined Functions/MATLAB Function', ...
    model + "/World pose and velocity", 'Position', [1690 173 1830 230]);
chart = find(sfroot, '-isa', 'Stateflow.EMChart', 'Path', getfullname(pose));
chart.Script = sprintf(['function [Pose, Velocity] = actorState(x, v)\n' ...
    'Pose = [0 1 0 0; -1 0 0 0; 0 0 1 0; 0 0 0 1];\nPose(1,4) = x + %.17g;\nPose(2,4) = %.17g;\n' ...
    'Velocity = [v, 0, 0];\nend\n'], cfg.startX, cfg.laneY);
bus = add_block('simulink/Signal Routing/Bus Creator', model + "/Actor pose bus", ...
    'Inputs', '4', 'OutDataTypeStr', 'Bus: BusActorRuntime', ...
    'NonVirtualBus', 'on', 'Position', [1930 123 1960 306]);
send = add_block('simulink/Messages & Events/Send', model + "/Send pose", ...
    'Position', [2030 179 2105 220]);
actorID = add_block('simulink/Sources/Constant', model + "/ActorID", ...
    'Value', sprintf('uint64(%d)', actor), 'Position', [1710 117 1780 147]);
angularVelocity = add_block('simulink/Sources/Constant', model + "/AngularVelocity", ...
    'Value', '[0 0 0]', 'VectorParams1D', 'off', 'Position', [1710 267 1780 297]);
for index = 1:2
    sample = add_block('simulink/Discrete/Zero-Order Hold', model + "/Sample " + index, ...
        'SampleTime', num2str(cfg.dt), 'Position', [1530 175 + 40*index 1600 200 + 40*index]);
    if actor==1
        src=["Lider p","Lider v"];
        ports=port(model+"/"+src(index),"Outport");
        signal=ports(1);
    else
        ports=port(model+"/Takipci "+(actor-1),"Outport");
        signal=ports(index);
    end
    connect(model,signal,sample,1);
    connect(model, port(sample, "Outport"), pose, index);
end
posePorts = get_param(pose, 'PortHandles').Outport;
sources = [port(actorID, "Outport"), posePorts, port(angularVelocity, "Outport")];
signalNames = ["ActorID" "Pose" "Velocity" "AngularVelocity"];
for index = 1:4
    line = connect(model, sources(index), bus, index);
    set_param(line, 'Name', signalNames(index));
end
connect(model, port(bus, "Outport"), send, 1);
connect(model, port(send, "Outport"), writer, 1);
set_param(model, 'InitFcn', 'load(''rrScenarioSimTypes.mat'',''BusActorRuntime'');');
end

function result = port(blockPath, direction)
ports = get_param(blockPath, 'PortHandles');
result = ports.(direction);
end

function line = connect(model, source, destination, index)
inputs = port(destination, "Inport");
line = add_line(model, source, inputs(index), 'autorouting', 'on');
end

