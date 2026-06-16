' Change to use DT(x,y) for fractional metric (Borgefors) and 5x5 template plus cost weighting
' 9/10/02
' Including costs and Angel/Hyman/Wardrop model

DIM DT(100,100)
DIM COST(100,100)
DIM LDM(9)
DIM DX(9)
DIM DY(9)

' set parameters for cost function/velocity field
w = 1
' q = 0.25 - Wardrop's value (sqrt of radius)
' q = 0.5 - Angel & Hymans initial value (proportional to radius)
' if z<>v then models are assymetric

q=0.25
z=1
v=1

check = 1

for i = 0 to 99
for j = 0 to 99
        COST(i,j)=w*(z*(i-50)^2+v*(j-50)^2)^q
next j
next i

for i = 0 to 99
for j = 0 to 99
        if COST(i,j)<>0 then
            COST(i,j)=100/COST(i,j)
        end if
next j
next i

COST(50,50)=200

if check = 1 then
Print "DSAA"
Print "96 96"
Print "0.0 100.0"
Print "0.0 100.0"
Print "0.0 10.0"
for i = 2 to 97
for j = 2 to 97
    Print COST(i,j);" ";
next j
print
next i
end
end if


' p = lattice step size
p=0.01

for i = 0 to 99
for j = 0 to 99
    DT(i,j)=9999
next j
next i

DT(40,50)=0

ydim = 97
xdim = 97

iter = 5

for l = 1 to iter
' forwards
LDM(0)=2.2062
LDM(1)=2.2062
LDM(2)=2.2062
LDM(3)=1.4141
LDM(4)=0.9866
LDM(5)=1.4141
LDM(6)=2.2062
LDM(7)=0.9866
LDM(8)=0

DX(0)=-1
DX(1)=1
DX(2)=-2
DX(3)=-1
DX(4)=0
DX(5)=1
DX(6)=2
DX(7)=-1
DX(8)=0

DY(0)=-2
DY(1)=-2
DY(2)=-1
DY(3)=-1
DY(4)=-1
DY(5)=-1
DY(6)=-1
DY(7)=0
DY(8)=0


for y = 2 to ydim
for x = 2 to xdim
    d0=DT(x,y)
    for i = 0 to 8
        r=x+DX(i)
        c=y+DY(i)
        d=DT(r,c)
        d0=min(d+LDM(i)*p*(COST(r,c)),d0)
    next i

DT(x,y)=d0
next x
next y

' backwards
LDM(0)=0
LDM(1)=0.9866
LDM(2)=2.2062
LDM(3)=1.4141
LDM(4)=0.9866
LDM(5)=1.4141
LDM(6)=2.2062
LDM(7)=2.2062
LDM(8)=2.2062

DX(0)=0
DX(1)=1
DX(2)=-2
DX(3)=-1
DX(4)=0
DX(5)=1
DX(6)=2
DX(7)=-1
DX(8)=1

DY(0)=0
DY(1)=0
DY(2)=1
DY(3)=1
DY(4)=1
DY(5)=1
DY(6)=1
DY(7)=2
DY(8)=2

for y = ydim to 2 step -1
for x = xdim to 2 step -1
    d0=DT(x,y)
    for i = 0 to 8
        r=x+DX(i)
        c=y+DY(i)
        d=DT(r,c)
        d0=min(d+LDM(i)*p*(COST(r,c)),d0)
    next i

DT(x,y)=d0
next x
next y

next l

Print "DSAA"
Print "96 96"
Print "0.0 100.0"
Print "0.0 100.0"
Print "0.0 20.0"
for i = 2 to 97
for j = 2 to 97
    Print DT(i,j);" ";
next j
    print
next i

end

