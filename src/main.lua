mapname = "txo"

idlist = {
    "txo",
    "txo_map2"
}

warp = {
    {"txo", 10, 22, "txo_map2", 10, 26},
    {"txo_map2", 10, 22, "txo", 10, 26}
}

function _init()
    bbsmode = false
    if stat(101) != nil then
        bbsmode = true
        menuitem(1, "force preload", preload)
    end

    if bbsmode then
        for id in all(idlist) do
            if reload(0,0,1,id..".p8.png") == 0 then
                preload()
            end
        end
        reload(0,0,1)
    end

    printh("INIT", "log.txt", true)
    palt(0,false)
    palt(14,true)
    poke(0x5f2e,1)
    pal(10,-4,1)
    pal(13,-5,1)
    pal(9,-12,1)
    
    px=64
    py=64
    
    mapx=flr(48/16)*128
    mapy=0
    
    mode="idle"
    
    walkanih={4,6} -- horizontal (left/right)
    walkaniu={2} --up
    walkanid={0} --down
    
    coll={4,9,4,12}   --left
    colr={11,9,11,12} --right
    colu={6,7,9,7}    --up
    cold={6,15,9,15}  --down
    colul={4,9,6,7,4,7}  			--upleft
    coldl={4,12,6,15,4,15}  --downleft
    colur={11,9,9,7,11,7} 		--upright
    coldr={11,12,9,15,11,15}--downright
    col=cold
    
    panit=0
    paniframe=1
    pani=walkanid
    paniflip=false
    
    lastbtn=0
    
    tframe=0
end

function preload()
    cstore(0,0,0x4300,idlist[1]..".p8.png")

    add(idlist,idlist[1])
    deli(idlist,1)
    load("#"..idlist[1],nil,unsplit(idlist))
end

function unsplit(arr)
    local ret=""
    for v in all(arr) do
        if ret == "" then
            ret = v
        else
            ret..=","..v
        end
    end
    return ret
end

function _draw()
    tframe+=1
    cls()
    map(0,0,-mapx,-mapy)
    spr(pani[paniframe],px,py,2,2,paniflip)
end

function _update60()
 if mode=="idle" then
 	checkbutts()
 elseif mode=="scroll" then
  movemap()
 end
end

function movemap()
 mapx+=psx
 mapy+=psy
 px-=psx*0.875
 py-=psy*0.875
 
 dist-=1
 if dist<=0 then
  mode="idle"
 end
 aniplayer()
end

function moveplayer()
 px+=psx
 py+=psy 

 for w in all(warp) do
    if w[1] == mapname and abs(w[2] - flr((px + 4 + mapx) / 8)) < 2 and w[3] == flr((py + mapy) / 8) then
        mapname = w[4]
        if bbsmode then
            reload(0, 0, 0x4300, mapname..".p8.png")
        else
            reload(0, 0, 0x4300, mapname..".p8")
        end

        px=w[5]%16*8
        py=w[6]%16*8
        mapx=flr(w[5]/16)*128
        mapy=flr(w[6]/16)*128
    end
 end
end

function aniplayer()
    panit+=1
    
    if panit>=8 then
        panit=0

        if #pani == 1 then
            faniplayer()
        else
            saniplayer()
        end
    end
end

function faniplayer()
    if paniflip then
        paniflip = false
    else
        paniflip = true
    end
end

function saniplayer()
    paniframe+=1
    if paniframe>2 then
        paniframe=1
    end
end

function checkbutts()
 local press=0
 psx=0
 psy=0

 if btn(⬆️) and btn(⬅️) then
  psx,psy=-0.7,-0.7
  press=2
  col=colul
 elseif btn(⬆️) and btn(➡️) then
  psx,psy=0.7,-0.7
  press=2
  col=colur
 elseif btn(⬇️) and btn(⬅️) then
  psx,psy=-0.7,0.7
  press=2
  col=coldl
 elseif btn(⬇️) and btn(➡️) then
  psx,psy=0.7,0.7
  press=2
  col=coldr
 elseif btn(⬅️) then
  psx=-1
  pani=walkanih
  paniflip=false
  press=1
  col=coll
 elseif btn(➡️) then
  psx=1
  pani=walkanih
  paniflip=true
  press=1
  col=colr
 elseif btn(⬆️) then
  psy=-1
  pani=walkaniu
  press=1
  col=colu
 elseif btn(⬇️) then
  psy=1
  pani=walkanid
  press=1
  col=cold
 end
 
 if press>0 then
  
  --anti cobblestone
  if lastbtn!=btn() then
   px=flr(px)
   py=flr(py)   
  end
  
  local nocol=checkmove(psx,psy)
  
  if nocol==false then
   if press==1 then
    --corner slip
    local slpx=psx==0 and 1 or 0
    local slpy=psy==0 and 1 or 0
    
    local j=1
    repeat
	    for i=1,3 do
	     local slpdx=psx+slpx*i*j
	     local slpdy=psy+slpy*i*j
	     if checkmove(slpdx,slpdy) then
	      psx=sgn(slpdx)
	      psy=sgn(slpdy)
	      nocol=true
	      break
	     end
	    end
	    j-=2
    until nocol or j<-1
   
   elseif press>=2 then
    --diagnoal slide
	   if checkmove(psx,0) then
	    psy=0
	    psx=psx/0.7
	    nocol=true
	   elseif checkmove(0,psy) then
	    psx=0
	    psy=psy/0.7
	    nocol=true   
	   end
   end
  end
  
	 if nocol then
	  local newx,newy=px+psx,py+psy
   if newx>113 or
      newy>113 or
      newx<-1 or
      newy<-1  then
   	mode="scroll"
   	dist=32
   	if newx>113 then
   		psx,psy=4,0
   	elseif newy>113 then
   		psx,psy=0,4
   	elseif newx<-1  then
   	 psx,psy=-4,0
   	else
   	 psx,psy=0,-4
   	end
   	movemap() 
   else
  	 moveplayer()
   end
	 end
	 
	 aniplayer()
 else
  panit=7
  paniframe=1
 end
 
 lastbtn=btn()
end

function checkmove(dx,dy)
 local newx=px+dx
 local newy=py+dy
 
 points={}
 for j=1,#col,2 do
 	add(points,{newx+col[j],newy+col[j+1],7})
 end
 
 for p in all(points) do
  if not walkable(p[1],p[2]) then
   p[3]=8
   return false
  end
 end
 return true
end

function walkable(pnx,pny)
 mytile=mget((pnx+mapx)/8,(pny+mapy)/8)
 return not fget(mytile,0)
end