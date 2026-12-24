function R=wp5_base(root)
src=fullfile(root,"..","kodlar");
addpath(src,fullfile(src,"Gecikme"),fullfile(src,"CACC_Coklu"),fullfile(root,"models"));
p=konvoy_parametreleri();
S=konvoy_senaryolari();
setup=fileread(fullfile(src,"CACC","CACC_yonetim.m"));
for f=["h","dt","tauc_sabit","en_yeni_mesaj"]
    v=regexp(setup,"(?m)^"+f+"\s*=\s*([\d.]+)\s*;","tokens","once");
    p.(f)=str2double(v{1});
end
assert(p.N==3 && p.dt==.01 && p.h==.6 && p.tauc_sabit==.1)
p.Kd=p.kv;
p.tauc_max=p.tauc_sabit+p.dt;
R=struct([]);
for n=[2 4]
    s=S(n);
    for ctl=["ACC","CACC"]
        c=ctl=="CACC";
        tag=string(s.ad)+"_"+ctl;
        name="Base_"+tag;
        p.v0=s.v0; p.lider_ivme=s.profil; p.T_stop=s.T;
        p.p0=-(1:p.N)*(p.L+p.d0+p.h*p.v0);
        p.Kf=p.ka*c; p.tauc_profil=[0 p.tauc_sabit;s.T p.tauc_sabit];
        konvoy_model_olustur(char(name),char(fullfile(root,"models")),c);
        load_system(name);
        clean=onCleanup(@()close_system(name,0));
        w=get_param(name,'ModelWorkspace');
        for f=string(fieldnames(p))'
            assignin(w,char(f),p.(f));
        end
        add_block('built-in/Mux',name+"/Positions",'Inputs','4','Position',[1300 555 1305 635]);
        add_block('built-in/ToWorkspace',name+"/x_log",'VariableName','x_log',...
            'SaveFormat','Array','MaxDataPoints','inf','Position',[1360 565 1420 595]);
        i=0;
        for srcName=["Lider p","Takipci 1","Takipci 2","Takipci 3"]
            i=i+1;
            add_line(name,srcName+"/1","Positions/"+i,'autorouting','on');
        end
        add_line(name,'Positions/1','x_log/1');
        save_system(name);
        o=sim(name);
        z=p; z.ka=p.Kf;
        q=konvoy_kostur(z,p.h,s,struct('tauc',c*p.tauc_sabit),p.dt);
        fprintf('%s raw minV=%g minD=%g maxE=%g guarded minD=%g maxE=%g\n',tag,...
            min(o.v_log,[],'all'),min(o.d_log,[],'all'),max(abs(o.e_log),[],'all'),...
            min(q.d_log,[],'all'),max(abs(q.e_log),[],'all'));
        save(fullfile(root,'results',tag+'_raw.mat'),'o','q','p');
        clear clean
        r=struct('tag',tag,'p',p,'name',name,'t',o.tout,'x',o.x_log,'v',o.v_log,...
            'a',o.a_log,'d',o.d_log,'e',o.e_log);
        R=[R r]; %#ok<AGROW>
    end
end
save(fullfile(root,'results','bases.mat'),'R');
end
