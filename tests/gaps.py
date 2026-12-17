# gaps.py SECONDS: prints gaps over 60 ms in the packets sent to Bluetooth adapter hci0. Play audio meanwhile. No root needed.
import ctypes,fcntl,struct,time,sys
from datetime import datetime
libc=ctypes.CDLL(None); fd=libc.socket(31,3|0o2000000,1)
def st():
    b=bytearray(202); fcntl.ioctl(fd,0x800448d3,b); v=struct.unpack_from('10I',b,52); return v[4],v[9],v[3],v[2]
def psi(): return int(open('/proc/pressure/cpu').readline().split('total=')[1])
D=float(sys.argv[1]); t0=last=time.monotonic(); p=p0=st(); late=0; gaps=[]; sec=t0; sp=p; secs=[]; pp=psi(); prev=t0
while time.monotonic()-t0<D:
    time.sleep(.002); now=time.monotonic(); c=st()
    if now-prev>.02: late+=1
    prev=now
    if c[0]!=p[0]:
        g=now-last
        if g>.06: gaps.append(g); print(datetime.now().strftime('%H:%M:%S.%f')[:-3],'t=%.2f'%(now-t0),'no packets for %d ms'%(g*1000),'then burst',c[0]-p[0],'hci events during',c[2]-pe)
        last=now; pe=c[2]
    p=c
    if now-sec>=1: secs.append((c[0]-sp[0])/(now-sec)); sec=now; sp=c
    if 'pe' not in dir(): pe=c[2]
T=time.monotonic()-t0
print('secs',' '.join('%.0f'%s for s in secs))
print('packets',p[0]-p0[0],'bytes/pkt %.0f'%((p[1]-p0[1])/max(1,p[0]-p0[0])),'gaps>60ms',len(gaps),'sum %.2fs'%sum(gaps),'sampler late',late,'cmds sent',p[3]-p0[3],'cpu psi us',psi()-pp)
