w=100;
im=zeros(w,w,3);
c=0;
tone=255;
list=[];
stringlist=[];

while 1==1
    c=c+1;
    rgb=ceil(rand(1,3)*255);
    im(:,:,1)=rgb(1);
    im(:,:,2)=rgb(2);
    im(:,:,3)=rgb(3);
    temp_im=uint8(round(im-1));
    imagesc(temp_im); hold
    title(strcat('no',num2str(c),' ','R',num2str(rgb(1)),' G',num2str(rgb(2)),' B',num2str(rgb(3))));
    list=[list; [c rgb]];
    
    Colornames(c).color = input('what color is this? ', 's'); % color description
    pause(0.02)
    str='                                          ';
    str1=[num2str(c),' ',num2str(rgb(1)),' ',num2str(rgb(2)),' ',num2str(rgb(3)),' ',Colornames(c).color];
    lstr=length(str1);
    str(1:lstr)=str1;
    stringlist=[stringlist;str]
end



% for i=1:5:255
%     tone=i
%     sat=50
% 
%     sidevector=[0 1 1]   %rotate this one?
%     
%     R=tone+sat*sidevector(1); R=min([255 R]);
%     G=tone+sat*sidevector(2); G=min([255 G]);
%     B=tone+sat*sidevector(3); B=min([255 B]);
% 
%     im(:,:,1)=R;
%     im(:,:,2)=G;
%     im(:,:,3)=B;           
%     temp_im=uint8(round(im-1));
%     imagesc(temp_im); hold
%     title(strcat('no',num2str(c),' ','R',num2str(R),' G',num2str(G),' B',num2str(B)));
%     list=[list; [c R G B]];
%     [~]=ginput(1);
%     pause(0.02)
% end
% 
% for i=0:80:255
%     for j=0:80:255
%         for k=0:80:255
%             c=c+1;
%             
%             R=ceil(i);
%             G=ceil(j);
%             B=ceil(k);
%             
%             im(:,:,1)=R;
%             im(:,:,2)=G;
%             im(:,:,3)=B;           
%             im=im/sat*125;
%             temp_im=uint8(round(im-1));
%             imagesc(temp_im); hold
%             title(strcat('no',num2str(c),' ','R',num2str(R),' G',num2str(G),' B',num2str(B)));
%             list=[list; [c R G B]];
%             [~]=ginput(1);
%             pause(0.3)
%         end
%     end
% end
