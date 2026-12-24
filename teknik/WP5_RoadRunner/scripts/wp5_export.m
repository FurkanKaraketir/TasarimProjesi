function wp5_export(root,app,r)
% R2026a follow mode accepts a focal actor, height and distance.
setCameraMode(app,"follow",FocusActorID=3,FollowHeight=62,FollowDistance=46);
target=fullfile(root,"scenes","WP5","Exports");
% OpenCV's Windows writer in this build fails on non-ASCII output paths.
folder=string(tempdir);
assert(all(double(char(folder))<128),'Use an ASCII TEMP path for RoadRunner recording.');
fprintf("Exporting %s\n",r.tag);
% Use a fresh name to prevent an old file being mistaken for a new export.
[~,stem]=fileparts(tempname(folder));
exportVideo(app,VideoFolder=folder,FileName=stem,VideoResolution="HD");
timer=tic;
while toc(timer)<20
    f=dir(fullfile(folder,stem+".*"));
    if numel(f)==1 && f.bytes>0
        [~,~,ext]=fileparts(f.name);
        if any(strcmpi(ext,{'.mp4','.avi'}))
            try
                reader=VideoReader(fullfile(folder,f.name));
                duration=reader.Duration;
                clear reader
                if abs(duration-r.p.T_stop)<.2
                    movefile(fullfile(folder,f.name),fullfile(target,r.tag+ext),'f');
                    fprintf("Exported %s, %.3f s\n",r.tag,duration);
                    return
                end
            catch
                % The exporter may still be finalising the media container.
            end
        end
    end
    pause(1);
end
error('Check raw video in %s for %s',folder,r.tag);
end
