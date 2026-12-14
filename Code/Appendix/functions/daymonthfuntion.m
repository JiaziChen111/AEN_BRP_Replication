% This function transforms daily data to monthly data.
% Daily data should have its first column as a format of "yyyymmdd". 

function [monthdata,dates, dates_clear]=daymonthfuntion(daydata)

format='yyyymmdd';
date=cellstr(num2str(daydata(:,1)));
date=datenum(date,format);

daydata=[date datevec(date) daydata];
miny=min(daydata(:,2));
maxy=max(daydata(:,2));
monthdata=[];

ii =0;
for year=miny:maxy
    for month=1:12
        datatem=daydata(daydata(:,2)==year,:);
        datatem=datatem(datatem(:,3)==month,:);
        maxd=max(datatem(:,4));
        
       
        
        datatem_med=datatem(datatem(:,4)==maxd,:); % to get end of the month data use maxd. can use min to get the beginning data.
        
        if isnan(datatem_med(:,end))
            ii = ii+1
            datatem=datatem(datatem(:,4)==maxd-1,:);
        else
            datatem=datatem(datatem(:,4)==maxd,:);
        end
        
        monthdata=[monthdata;datatem];
    end
end

dates=monthdata(:,1); 
dates_clear=monthdata(:,2:8);
monthdata=monthdata(:,9:end);
