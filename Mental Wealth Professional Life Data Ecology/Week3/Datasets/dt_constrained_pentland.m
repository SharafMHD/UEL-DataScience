% Simple distance transform function using Chamfer metrics
% DT(x,y) with integer or fractional metric (Borgefors/Butt and Maragos)
% and 5x5 template
% Program yields a symmetric (hexadecagon) surface about the sampled point 
% M J de Smith - 18/5/03 for MATLAB (as a template prog)

% Gradient constrained version, 01/01/04
tic
HT=load('c:\mapdata\pentland\pentland.txt'); % 400x400 array of heights

% define arrays and dimensions
DT=ones(400,400)*999; DT(200,200)=0; % input image
XV=zeros(400,400);YV=zeros(400,400); ptrace=zeros(1);% vector trace arrays
LDM=zeros(9,1); DX=zeros(9,1); DY=zeros(9,1); % Local Distance Metric (LDM) and mask arrays
distarray=zeros(8,12); xdim = 398; ydim = 398; scale=25; iternum=5;output=0;

% increment for range of slope values - paths saved for each in selected
% case
for sl=1:1:5
    slopemax=0.07+sl/100
    tst=65+sl
% define chamfer values
a1=2.2062; a2=1.4141; a3=0.9866;

for iter=1:1:iternum
% forward scan
LDM(1)=a1;LDM(2)=a1;LDM(3)=a1;LDM(4)=a2;LDM(5)=a3;LDM(6)=a2;LDM(7)=a1;LDM(8)=a3;LDM(9)=0;
DX(1)=-2;DX(2)=-2;DX(3)=-1;DX(4)=-1;DX(5)=-1;DX(6)=-1; DX(7)=-1;DX(8)=0;DX(9)=0;
DY(1)=-1;DY(2)=1;DY(3)=-2;DY(4)=-1;DY(5)=0;DY(6)=1;DY(7)=2;DY(8)=-1;DY(9)=0;

for i = 3:xdim
for j = 3:ydim
    d0=DT(i,j);
    for k = 1:9
        r=i+DX(k); c=j+DY(k); d=DT(r,c); 
        if LDM(k)>0
            slope=abs(HT(i,j)-HT(r,c))/(scale*LDM(k));
        else
            slope = 0;
        end %if
        if ((d+LDM(k))<d0) & (slope < slopemax)
            d0=d+LDM(k);
            XV(i,j)=DX(k);
            YV(i,j)=DY(k);
        end %if
    end % k
    DT(i,j)=d0;
end % j
end % i

% backwards scan
LDM(1)=0;LDM(2)=a3;LDM(3)=a1;LDM(4)=a2;LDM(5)=a3;LDM(6)=a2;LDM(7)=a1;LDM(8)=a1;LDM(9)=a1;
DX(1)=0;DX(2)=0;DX(3)=1;DX(4)=1;DX(5)=1;DX(6)=1;DX(7)=1;DX(8)=2;DX(9)=2; 
DY(1)=0;DY(2)=1;DY(3)=-2;DY(4)=-1;DY(5)=0;DY(6)=1;DY(7)=2;DY(8)=-1;DY(9)=1;

for i = xdim:-1:3
for j = ydim:-1:3
    d0=DT(i,j);
    for k = 1:9
        r=i+DX(k); c=j+DY(k); d=DT(r,c); 
        if LDM(k) >0
            slope=abs(HT(i,j)-HT(r,c))/(scale*LDM(k));
        else
            slope = 0;
        end %if
        if ((d+LDM(k))<d0) & (slope < slopemax)
            d0=d+LDM(k);            
            XV(i,j)=DX(k);
            YV(i,j)=DY(k);
        end %if
    end % k
    DT(i,j)=d0;
end % j
end % i
end % iter

% path tracing stage
% start of path in i,j coordinates
pi4=pi/4;
for t=0:7
ptrace(1,1)=int16(200+150*sin(t*pi4)); ptrace(1,2)=int16(200+150*cos(t*pi4)); total=1;i=1;
while total>0
    i=i+1;
    xstep=XV(ptrace(i-1,1),ptrace(i-1,2));
    ystep=YV(ptrace(i-1,1),ptrace(i-1,2));
    total=abs(xstep)+abs(ystep);
    ptrace(i,1)=ptrace(i-1,1)+xstep;
    ptrace(i,2)=ptrace(i-1,2)+ystep;
end
% plot(ptrace(:,1),ptrace(:,2),'-r','LineWidth',2)
ts=char(t+75);
filename=['c:\mapdata\pentland\paths\ptrace' ts '.txt'];
fid1=fopen(filename,'w');
fprintf(fid1,'x,y\n');
lptrace=size(ptrace);
for i=1:lptrace
    fprintf(fid1,'%7.2f',ptrace(i,2)); % cols/x
    fprintf(fid1,',');
    fprintf(fid1,'%7.2f',400-ptrace(i,1)); % rows/y
    fprintf(fid1,'\n');
end
fclose(fid1);

% for input to spline prog
if t==6 & sl==3
filename=['c:\mapdata\pentland\paths\pq' tst '.txt'];
fid1=fopen(filename,'w');
lptrace=size(ptrace);
for i=1:lptrace-1
    x1=ptrace(i,1);
    y1=ptrace(i,2);
    z1=HT(x1,y1);
    fprintf(fid1,'%7.2f',x1); 
    fprintf(fid1,' ');
    fprintf(fid1,'%7.2f',y1); 
    fprintf(fid1,' ');
    fprintf(fid1,'%7.2f',z1);   
    fprintf(fid1,'\n');
end
fclose(fid1);
end

% calc paths lengths (planar and surface) and max gradient
dist=0; sdist=0; sgradmax=0;z1max=0;z2max=0;x1c=0;x2c=0;y1c=0;y2c=0;
for i=1:lptrace-1
    x1=ptrace(i,1);
    x2=ptrace(i+1,1);
    y1=ptrace(i,2);
    y2=ptrace(i+1,2);
    dx2=(x1-x2)^2; 
    dy2=(y1-y2)^2; 
    distinc=sqrt(dx2+dy2);
    dist=dist+distinc;
    z1=HT(x1,y1);
    z2=HT(x2,y2);
    if distinc>0
    sgrad=abs(z1-z2)/(scale*distinc);
        if sgrad>sgradmax
            sgradmax=sgrad;
            z1max=z1;
            z2max=z2;
            x1c=x1;
            x2c=x2;
            y1c=y1;
            y2c=y2;
        end %if
    end %if
    dz2=(z1-z2)^2/scale;
    sdist=sdist+sqrt(dx2+dy2+dz2);
end % i
distarray(t+1,1)=dist;
distarray(t+1,2)=sdist;
distarray(t+1,3)=sgradmax;
distarray(t+1,4)=x1c;
distarray(t+1,5)=x2c;
distarray(t+1,6)=y1c;
distarray(t+1,7)=y2c;
distarray(t+1,8)=z1max;
distarray(t+1,9)=z2max;
distarray(t+1,10)=lptrace(1,1);
distarray(t+1,11)=ptrace(1,2);
distarray(t+1,12)=ptrace(1,1);
ptrace=zeros(1);
end %t

end % slopemax iter
toc
% trim borders
DT(399:400,:)=[];DT(:,399:400)=[];DT(1:2,:)=[];DT(:,1:2)=[];
XV(399:400,:)=[];XV(:,399:400)=[];XV(1:2,:)=[];XV(:,1:2)=[];
YV(399:400,:)=[];YV(:,399:400)=[];YV(1:2,:)=[];YV(:,1:2)=[];

if output==1
fid1=fopen('c:\dt5.grd','w');
fid2=fopen('c:\xv5.grd','w');
fid3=fopen('c:\yv5.grd','w');

fprintf(fid1,'DSAA\n');
fprintf(fid1,'396 396\n');
fprintf(fid1,'1 396\n');
fprintf(fid1,'1 396\n');
fprintf(fid1,'0 1000\n');

for i = 396:-1:1
for j = 1:396
    fprintf(fid1,'%7.2f',DT(i,j));
end
    fprintf(fid1,'\n');
end
fclose(fid1);

fprintf(fid2,'DSAA\n');
fprintf(fid2,'396 396\n');
fprintf(fid2,'1 396\n');
fprintf(fid2,'1 396\n');
fprintf(fid2,'-2 2\n');

for i = 396:-1:1
for j = 1:396
    fprintf(fid2,'%4.0f',XV(i,j));
end
    fprintf(fid2,'\n');
end
fclose(fid2);

fprintf(fid3,'DSAA\n');
fprintf(fid3,'396 396\n');
fprintf(fid3,'1 396\n');
fprintf(fid3,'1 396\n');
fprintf(fid3,'-2 2\n');

for i = 396:-1:1
for j = 1:396
    fprintf(fid3,'%4.0f',YV(i,j));
end
    fprintf(fid3,'\n');
end
fclose(fid3);
end % output