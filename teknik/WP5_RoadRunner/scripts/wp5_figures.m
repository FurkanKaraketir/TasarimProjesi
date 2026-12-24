function wp5_figures(root,R)
for i=[1 3]
    a=R(i); b=R(i+1); tag=extractBefore(a.tag,"_");
    f=figure('Visible','off','Color','white','Position',[0 0 1250 1450],'Theme','light');
    tl=tiledlayout(f,5,2,'Padding','compact','TileSpacing','compact');
    labels=["Position (m)" "Speed (m/s)" "Acceleration (m/s^2)" "Gap (m)" "Spacing error (m)"];
    keys=["x","v","a","d","e"];
    colors=[.82 .22 .09;.03 .36 .65;.02 .55 .42;.51 .24 .66];
    for k=1:5
        for r=[a b]
            ax=nexttile(tl);hold(ax,"on");colororder(ax,colors(1+(k>=4):end,:));
            plot(ax,r.t,r.(keys(k)),'LineWidth',1.45);
            ax.FontSize=11;ax.Box='off';ax.XLim=[0 r.t(end)];grid(ax,'on');
            ylabel(ax,labels(k));
            if k==1
                title(ax,strrep(r.tag,'_','  /  '));
                legend(ax,["Leader","Follower 1","Follower 2","Follower 3"],'Orientation','horizontal','Location','northwest');
            elseif k==4
                yline(ax,r.p.d0,'--','d_0');
            elseif k==5
                xlabel(ax,'Time (s)');
            end
        end
    end
    exportgraphics(f,fullfile(root,"figures",tag+"_states.png"),'Resolution',220);
    exportgraphics(f,fullfile(root,"figures",tag+"_states.pdf"),'ContentType','vector');
    close(f);
end
for r=R
    file=fullfile(root,"results",r.tag+"_live.mat");
    if ~isfile(file),continue;end
    load(file,"D");
    if size(D.x,1)~=numel(r.t),continue;end
    E=hypot(D.x-r.x,D.y);
    f=figure('Visible','off','Color','white','Position',[0 0 1140 410],'Theme','light');
    tl=tiledlayout(f,1,2,'TileSpacing','compact','Padding','compact');
    nexttile(tl);hold on;colororder(colors);plot(r.t,1000*E,'LineWidth',1.2);grid on
    ylim([0 max(1e-12,1300*max(E,[],'all'))]);xlabel('Time (s)');ylabel('Position error (mm)');legend("V"+(0:3),'Orientation','horizontal');
    nexttile(tl);bar(0:3,1000*[max(E);sqrt(mean(E.^2))]');grid on
    ylim([0 max(1e-12,1350*max(E,[],'all'))]);xlabel('Vehicle index');ylabel('Position error (mm)');legend('Maximum','RMS');
    title(tl,strrep(r.tag,'_',' / ')+"    RoadRunner and Simulink");
    exportgraphics(f,fullfile(root,"figures",r.tag+"_agreement.png"),'Resolution',220);
    exportgraphics(f,fullfile(root,"figures",r.tag+"_agreement.pdf"),'ContentType','vector');
    close(f);
end
end
