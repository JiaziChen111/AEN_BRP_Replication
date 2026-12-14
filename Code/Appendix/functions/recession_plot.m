function h=recession_plot(newdata)
% Ploting the grey shadow bars

%Input:

%newdata:   the first column is the date, the second column is the
%recession indicator

%Output:

%h:         the grey shadow bars

n=newdata(:,1);
recession=newdata(:,end);
index=find(recession>0);
dif=index(2:end)-index(1:end-1);
IDX=find(dif~=1);
a=[];
for k=1:length(IDX)+1
    hold on
    if k==1
        s=fill([n(index(1)),n(index(1)),n(index(IDX(k))),n(index(IDX(k)))],[-10,20,20,-10],[0.5 0.5 0.5]);
    elseif k<length(IDX)+1
        s=fill([n(index(IDX(k-1)+1)),n(index(IDX(k-1)+1)),n(index(IDX(k))),n(index(IDX(k)))],[-10,20,20,-10],[0.5 0.5 0.5]);
        a=[a;[n(index(IDX(k-1)+1)),n(index(IDX(k)))]];
    elseif k==length(IDX)+1
        s=fill([n(index(IDX(k-1)+1)),n(index(IDX(k-1)+1)),n(index(end)),n(index(end))],[-10,20,20,-10],[0.5 0.5 0.5]);
    end
    set(s,'edgealpha',0,'facealpha',0.1)
end
grid on
h=gcf;
end