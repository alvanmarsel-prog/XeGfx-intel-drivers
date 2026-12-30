from pathlib import Path
import subprocess,json
for p in sorted(Path('.').glob('*.mov')):
 n=3600 if p.name.startswith('long') else 300 if p.name.startswith('low') else 30
 rate=60 if n>30 else 30
 d=json.loads(subprocess.check_output(['./ffprobe','-v','error','-show_packets','-show_entries','packet=pts_time:stream=avg_frame_rate,duration,nb_frames','-of','json',str(p)]))
 pts=sorted(float(r['pts_time']) for r in d['packets'])
 info=d['streams'][0]
 assert int(info['nb_frames'])==len(pts)==n and info['avg_frame_rate']==str(rate)+'/1',(p,info)
 assert abs(float(info['duration'])-n/rate)<.001
 assert max(abs(v-i/rate) for i,v in enumerate(pts))<.00001
 print(p,rate,n,'continuous PTS',info['duration'])
