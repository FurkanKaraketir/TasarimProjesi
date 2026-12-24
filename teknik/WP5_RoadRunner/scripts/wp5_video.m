function wp5_video(root,R)
% Keep the native RoadRunner capture spatially intact in the individual videos.
raw=fullfile(root,"scenes","WP5","Exports");
for i=[1 3]
    pair=R(i:i+1);
    for k=1:2
        tag=pair(k).tag;
        files=dir(fullfile(raw,tag+".*"));
        files=files(endsWith(lower(string({files.name})),[".mp4",".avi"]));
        assert(numel(files)==1,"Missing or ambiguous recording for "+tag);
        src{k}=VideoReader(fullfile(raw,files.name)); %#ok<AGROW>
        assert(abs(src{k}.Duration-pair(k).t(end))<.2,"Review video duration");
        out{k}=VideoWriter(fullfile(root,"videos",tag+".mp4"),"MPEG-4"); %#ok<AGROW>
    end
    tag=extractBefore(pair(1).tag,"_");
    out{3}=VideoWriter(fullfile(root,"videos",tag+"_ACC_vs_CACC.mp4"),"MPEG-4");
    fps=round(min([src{1}.FrameRate,src{2}.FrameRate,25]));
    for k=1:3
        out{k}.FrameRate=fps;out{k}.Quality=94;open(out{k});
    end
    clean=onCleanup(@()finishVideo(out));
    for frame=0:round(pair(1).t(end)*fps)-1
        t=frame/fps;
        for k=1:2
            r=pair(k);
            q=round(t/r.p.dt)+1;
            while hasFrame(src{k}) && (frame==0 || src{k}.CurrentTime<=t+1e-6)
                img{k}=readFrame(src{k}); %#ok<AGROW>
                if frame==0,break;end
            end
            ctrl=extractAfter(r.tag,"_");
            net="radar only";if k==2,net=sprintf("V2V %.0f ms",1000*r.p.tauc_sabit);end
            titleText=sprintf('%s   /   %s      %05.2f s      h = %.1f s      %s',tag,ctrl,t,r.p.h,net);
            speeds=sprintf('v  (m/s)    %5.2f     %5.2f     %5.2f     %5.2f',r.v(q,:));
            gaps=sprintf('d  (m)      %5.2f     %5.2f     %5.2f',r.d(q,:));
            bar=repmat(reshape(uint8([15 32 51]),1,1,3),106,1280,1);
            tint={[255 183 110],[85 218 200]};
            bar=insertText(bar,[18 3],titleText,FontSize=24,TextColor=tint{k},BoxOpacity=0);
            bar=insertText(bar,[18 39;18 70],[string(speeds);string(gaps)],FontSize=20,TextColor='white',BoxOpacity=0);
            full=[img{k};bar];
            writeVideo(out{k},full);
            panel{k}=[imresize(img{k},[540 960]);bar(:,1:960,:)]; %#ok<AGROW>
        end
        combined=[panel{1} panel{2}];
        writeVideo(out{3},combined);
        if frame==fps*(9+6*(i==3))
            imwrite(combined,fullfile(root,'figures',tag+'_capture.png'));
        end
    end
    clear clean
    for k=1:3
        z=VideoReader(fullfile(out{k}.Path,out{k}.Filename));
        assert(abs(z.Duration-pair(1).t(end))<.1);
        fprintf('%s %.3f s %d x %d\n',z.Name,z.Duration,z.Width,z.Height);
    end
end
end
function finishVideo(out)
for k=1:numel(out),close(out{k});end
end
