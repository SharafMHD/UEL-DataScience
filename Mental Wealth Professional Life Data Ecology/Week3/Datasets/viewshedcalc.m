map = 500*peaks(100);
maplegend = [ 1000 0 0];
[lat1,lon1,lat2,lon2]=deal(-0.027,0.05,-0.1,0.05);
[vismap,vismapleg] = viewshed(map,maplegend,lat1,lon1,100);
[vis,visprofile,dist,z,lattrk,lontrk] = los2(map,maplegend,lat1,lon1,lat2,lon2,20);

axesm('globe','geoid',almanac('earth','sphere','meters'))
meshm(vismap,vismapleg,size(map),map); axis tight
camposm(-10,-3,1e6); camupm(0,0)
colormap(flipud(jet(2))); brighten(0.75);
shading interp; camlight
% h = lcolorbar({'obscured','visible'});
%set(h,'Position',[.875 .45 .02 .1])
  
plot3m(lattrk([1;end]),lontrk([1; end]),z([1; end])+[1000],'g','linewidth',1)
plotm(lattrk(~visprofile),lontrk(~visprofile),z(~visprofile),'r.','markersize',5)
plotm(lattrk(visprofile),lontrk(visprofile),z(visprofile),'y.','markersize',5)

[lat1,lon1,lat2,lon2]=deal(-0.027,0.05,-0.1,0.07);
[vis,visprofile,dist,z,lattrk,lontrk] = los2(map,maplegend,lat1,lon1,lat2,lon2,20);
plot3m(lattrk([1;end]),lontrk([1; end]),z([1; end])+[1000],'g','linewidth',1)
plotm(lattrk(~visprofile),lontrk(~visprofile),z(~visprofile),'r.','markersize',5)
plotm(lattrk(visprofile),lontrk(visprofile),z(visprofile),'y.','markersize',5)

[lat1,lon1,lat2,lon2]=deal(-0.027,0.05,-0.1,0.09);
[vis,visprofile,dist,z,lattrk,lontrk] = los2(map,maplegend,lat1,lon1,lat2,lon2,20);
plot3m(lattrk([1;end]),lontrk([1; end]),z([1; end])+[1000],'g','linewidth',1)
plotm(lattrk(~visprofile),lontrk(~visprofile),z(~visprofile),'r.','markersize',5)
plotm(lattrk(visprofile),lontrk(visprofile),z(visprofile),'y.','markersize',5)
