function R=wp5_stop(root,R)
% Standstill constraint from konvoy_kostur, only on separate S4 copies.
for i=find(startsWith([R.tag],"S4"))
    r=R(i);
    name="Stop_"+r.tag;
    file=fullfile(root,"models",name+".slx");
    copyfile(fullfile(root,"models","Base_"+r.tag+".slx"),file,'f');
    load_system(file);
    cleaner=onCleanup(@()close_system(name,0));
    for j=0:3
        sys=name;prefix="Lider ";
        if j>0, sys=name+"/Takipci "+j; prefix="";end
        v=prefix+"v";a=prefix+"a";
        set_param(sys+"/"+v,'LimitOutput','on','LowerSaturationLimit','0','UpperSaturationLimit','inf');
        set_param(sys+"/"+a,'ExternalReset','level hold','ShowStatePort','on');
        add_block('built-in/Mux',sys+"/Stop inputs",'Inputs','2','Position',[850 370 855 415]);
        add_block('simulink/Discrete/Zero-Order Hold',sys+"/At step",'SampleTime','dt','Position',[880 370 930 412]);
        add_block('simulink/User-Defined Functions/Fcn',sys+"/Stopped",'Expr','(u(1)<=0)*(u(2)<0)','Position',[960 370 1100 410]);
        add_line(sys,v+"/1","Stop inputs/1",'autorouting','on');
        h=get_param(sys+"/"+a,'PortHandles');
        ports=get_param(sys+"/Stop inputs",'PortHandles');
        add_line(sys,h.State,ports.Inport(2),'autorouting','on');
        add_line(sys,"Stop inputs/1","At step/1");
        add_line(sys,"At step/1","Stopped/1");
        port=get_param(sys+"/Stopped",'PortHandles');
        add_line(sys,port.Outport,h.Inport(2),'autorouting','on');
    end
    save_system(name);
    o=sim(name);
    r.name=name;r.t=o.tout;r.x=o.x_log;r.v=o.v_log;r.a=o.a_log;r.d=o.d_log;r.e=o.e_log;
    load(fullfile(root,"results",r.tag+"_raw.mat"),"q");
    fprintf('%s minV=%g minDx=%g minD=%g maxE=%g maxRefDiff=%g\n',name,min(r.v,[],'all'),...
        min(diff(r.x),[],'all'),min(r.d,[],'all'),max(abs(r.e),[],'all'),max(abs(r.x-q.x_log),[],'all'));
    R(i)=r;
    clear cleaner
end
save(fullfile(root,'results','reference.mat'),'R');
end
