"""Small original instrumental cues using additive/FM synthesis and stereo delays."""
from pathlib import Path
import numpy as np,subprocess
root=Path(__file__).resolve().parents[1]/'game'/'audio'
rng=np.random.default_rng(433)
sr=32000
def record(name,x):
    x=np.int16(27000*np.tanh(x))
    subprocess.run(['ffmpeg','-loglevel','error','-y','-f','s16le','-ac','2','-ar',str(sr),'-i','-','-c:a','libvorbis','-q:a','5',str(root/(name+'.ogg'))],input=x.tobytes(),check=True)
def tone(n,t,decay=3):
    f=440*2**((n-69)/12)*2*np.pi
    return (np.sin(f*t+.76*np.exp(-6*t)*np.sin(f*2.002*t))+.22*np.sin(f*t*2.001)+.071*np.sin(f*3*t))*np.exp(-decay*t)*(1-np.exp(-98*t))
def song(name,bpm,roots,melody,club=False):
    beat=60/bpm
    length=beat*len(roots)*4
    x=np.zeros((round(sr*length),2))
    def add(b,sound,pan):
        idx=(int(b*sr*beat)+np.arange(len(sound)))%len(x)
        x[idx]+=sound[:,None]*np.array([1-pan,1+pan])
    t=np.arange(sr*3)/sr
    for i,base in enumerate(roots):
        chord=[base+12,base+(15 if base in [38,40,45,47] else 16),base+19,base+26]
        for j,n in enumerate(chord):
            add(i*4+j*.041,tone(n,t,1.7)*.10,(j-1)*.19)
            add(i*4+2.5+j*.02,tone(n,t,3.8)*.055,-.2)
        for j in range(8):
            b=i*4+j/2
            n=melody[(i*8+j)%len(melody)]
            if n:add(b,tone(n,t,3.4)*.21,.12)
            if j in [0,5]:add(b,tone(base,t,2.4)*.27,0)
            if j%2==0 and (club or i>=2):
                add(b,.31*np.exp(-13*t)*np.sin(2*np.pi*(44*t-1.6*np.exp(-42*t))),0)
            if j%2:
                add(b,.046*rng.normal(size=len(t))*np.exp(-62*t),-.35)
    x+=.19*np.roll(x[:,::-1],int(sr*beat*.75),axis=0)
    record(name,x)
song('ventanas',89,[41,43,40,45,38,43,36,36],[72,0,76,79,0,76,74,0,71,0,74,0,79,0,81,79,76,0,0,74,71,0,67,0,69,72,76,0,0,0,0,0,65,69,72,0,74,0,76,0,74,0,71,0,67,0,0,0,64,67,72,76,0,0,74,0,72,0,0,0,0,0,0,0])
song('planos',103,[38,43,36,45,38,43,40,45],[65,0,0,69,72,0,76,74,71,0,0,67,0,71,74,0,67,0,64,67,0,72,69,0,64,0,60,0,0,0,62,64])
song('azotea',124,[45,41,36,43,45,41,38,40],[69,69,0,76,0,81,79,76,0,72,0,72,77,0,79,77,76,0,0,72,79,0,79,0,71,0,74,0,0,0,67,0],True)
t=np.arange(3600)/sr
record('click',np.column_stack([tone(85,t,35)*.24]*2))
