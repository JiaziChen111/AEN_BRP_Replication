% This function transforms daily data to monthly data (average of the daily data for each month).
% Daily data should have its first column as a format of "yyyymmdd". 

function [monthdata,dates,dates_clear,monthaveragedata]=daymonthaveragefunction(daydata)

format='yyyymmdd';
date=cellstr(num2str(daydata(:,1)));
date=datenum(date,format);

daydata=[date datevec(date) daydata];
miny=min(daydata(:,2));
maxy=max(daydata(:,2));
monthdata=[];
monthave=[];

for year=miny:maxy
    for month=1:12
        datatem=daydata(daydata(:,2)==year,:);
        datatem=datatem(datatem(:,3)==month,:);
        data_month_ave=nanmean(datatem(:,end));
        maxd=max(datatem(:,4));
        datatem=datatem(datatem(:,4)==maxd,:); % to get end of the month data use maxd. can use min to get the beginning data.
        monthdata=[monthdata;datatem];
        monthave=[monthave;data_month_ave];
    end
end

dates=monthdata(:,1); 
dates_clear=monthdata(:,2:8);
monthaveragedata=[dates_clear(:,end),monthave(~isnan(monthave))]; % time + monthly average NS
monthdata=monthdata(:,9:end);

