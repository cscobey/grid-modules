"""Build and render the Grid Modules user guide. Requires reportlab and PyMuPDF."""
from pathlib import Path
from xml.sax.saxutils import escape
import math
from reportlab.platypus import SimpleDocTemplate,Paragraph,Spacer,Table,TableStyle,PageBreak,Flowable
from reportlab.lib.styles import getSampleStyleSheet,ParagraphStyle
from reportlab.lib import colors
from reportlab.lib.enums import TA_LEFT
from reportlab.lib.pagesizes import letter
ROOT=Path(__file__).resolve().parent.parent
OUT=ROOT/'output/pdf/Grid-Modules-User-Guide.pdf'
NAVY=colors.HexColor('#132337');TEAL=colors.HexColor('#0b766d');LIGHT=colors.HexColor('#eef4f7');GRAY=colors.HexColor('#526170')
styles=getSampleStyleSheet()
styles.add(ParagraphStyle(name='TitleGrid',fontName='Helvetica-Bold',fontSize=28,leading=32,textColor=NAVY,spaceAfter=14))
styles.add(ParagraphStyle(name='HeadingGrid',fontName='Helvetica-Bold',fontSize=19,leading=24,textColor=NAVY,spaceAfter=10))
styles.add(ParagraphStyle(name='SectionGrid',fontName='Helvetica-Bold',fontSize=11.5,leading=15,textColor=TEAL,spaceBefore=11,spaceAfter=6))
styles.add(ParagraphStyle(name='BodyGrid',fontName='Helvetica',fontSize=10,leading=14,textColor=NAVY,spaceAfter=7))
styles.add(ParagraphStyle(name='CellGrid',fontName='Helvetica',fontSize=9,leading=12,textColor=NAVY))
styles.add(ParagraphStyle(name='HeadCell',fontName='Helvetica-Bold',fontSize=9,leading=12,textColor=colors.white))
styles.add(ParagraphStyle(name='SmallGrid',fontName='Helvetica',fontSize=8,leading=11,textColor=GRAY,spaceAfter=6))
story=[]
def para(text,style='BodyGrid'):return Paragraph(text,styles[style])
def add(text,style='BodyGrid'):story.append(para(text,style))
def heading(text):add(text,'SectionGrid')
def page(title):story.append(PageBreak());add(title,'HeadingGrid')
def table(rows,widths=(166,358)):
 cells=[[para(escape(str(t)),'HeadCell' if i==0 else 'CellGrid') for t in row] for i,row in enumerate(rows)]
 t=Table(cells,colWidths=list(widths),hAlign='LEFT',repeatRows=1)
 t.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),NAVY),('VALIGN',(0,0),(-1,-1),'TOP'),('LEFTPADDING',(0,0),(-1,-1),9),('RIGHTPADDING',(0,0),(-1,-1),9),('TOPPADDING',(0,0),(-1,-1),7),('BOTTOMPADDING',(0,0),(-1,-1),7),('ROWBACKGROUNDS',(0,1),(-1,-1),[LIGHT,colors.white]),('LINEBELOW',(0,0),(-1,0),0.6,NAVY),('LINEBELOW',(0,1),(-1,-1),0.25,colors.HexColor('#d8e2e9'))]))
 story.append(t);story.append(Spacer(1,8))
class Layout(Flowable):
 def __init__(self):super().__init__();self.width=524;self.height=152
 def draw(self):
  c=self.canv
  for x,y,title,xy in [(354,84,'PO16','(0, 0)'),(0,6,'PBF4-1','(-2, -1)'),(177,6,'PBF4-2','(-1, -1)'),(354,6,'VSN1','(0, -1)')]:
   c.setFillColor(NAVY);c.roundRect(x,y,168,62,7,fill=1,stroke=0)
   c.setFillColor(colors.white);c.setFont('Helvetica-Bold',13);c.drawString(x+12,y+36,title)
   c.setFont('Helvetica',10);c.drawString(x+12,y+17,xy)
  c.setStrokeColor(TEAL);c.setLineWidth(2)
  c.line(168,37,177,37);c.line(345,37,354,37);c.line(438,68,438,84)
class Rings(Flowable):
 def __init__(self):super().__init__();self.width=524;self.height=190
 def draw(self):
  c=self.canv;c.setFillColor(NAVY);c.roundRect(0,0,524,190,7,stroke=0,fill=1)
  palette=[(1,.47,0),(0,.78,1),(1,0,.67),(.67,1,0)]
  for t,(radius,hits,steps,rot) in enumerate([(80,4,16,0),(61,2,16,4),(43,7,16,0),(25,3,5,0)]):
   col=colors.Color(*palette[t]);c.setStrokeColor(colors.Color(*(v*.5 for v in palette[t])));points=[]
   for i in range(steps):
    a=2*math.pi*i/steps+math.pi/2;x=150+radius*math.cos(a);y=95+radius*math.sin(a)
    if ((i+rot)*hits)%steps<hits:points.append((x,y))
   if len(points)>1:
    p=c.beginPath();p.moveTo(*points[0])
    for point in points[1:]:p.lineTo(*point)
    p.close();c.drawPath(p,stroke=1)
   for i in range(steps):
    a=2*math.pi*i/steps+math.pi/2;x=150+radius*math.cos(a);y=95+radius*math.sin(a)
    hit=((i+rot)*hits)%steps<hits;c.setFillColor(col if hit else colors.HexColor('#36414d'));c.circle(x,y,3 if t<2 else 2.5,fill=1,stroke=0)
   c.setFillColor(col);c.setFont('Helvetica-Bold',10);c.drawString(282,153-t*27,f'Track {t+1}: {hits} hits / {steps} steps')
  c.setFillColor(colors.white);c.setFont('Helvetica',9);c.drawString(282,35,'Each track has its own cycle length.')
add('GRID MODULES','TitleGrid')
add('User guide | MIDI-clocked Orbit setup','HeadingGrid')
add('PO16 + two PBF4s + VSN1R. Updated November 21, 2026.','SmallGrid')
add('Your VSN1 switches between a playable keyboard with parameter monitors and a four-track Orbit Euclidean sequencer. The existing bank controls, soft pickup and blinking-dot screensaver remain.')
heading('The current layout')
story.append(Layout())
heading('Load the matching profile onto each module')
table([['Module','Profile in Grid Editor'],['PO16','updated po16'],['Left PBF4','pfb4-1'],['Middle PBF4','pfb4 - 2'],['VSN1R','New VSN1R']])
add('<b>Clear -> Load -> Store</b> on each module. Load the JSON profile together with its bundled Lua files; use a recent Grid Editor with the File Manager package enabled. Keep the existing profile names when updating.')
add('Profiles live in the project\'s configs folder. If needed, locate the active folder through Grid Editor Preferences -> Library -> Open Grid user data folder -> configs.','SmallGrid')
page('1 / Keyboard and channel monitors')
add('Press the <b>VSN1 bottom utility/page button</b> to switch keyboard/monitors and Orbit. This switches the custom mode; it does not load a different Grid page.')
table([['Keyboard control','Action'],['Pads 0-7','Play eight scale notes. Releases keep the original note and MIDI channel even if you change settings while holding a pad.'],['Small button 11 / 12','Previous / next MIDI channel; wraps through all eight.'],['Hold 9 + turn wheel','Select scale.'],['Hold 10 + turn wheel','Select root note.'],['Turn wheel with no button held','Select octave.'],['Wheel click','Reserved; does nothing in keyboard mode.']])
heading('What the screen shows')
add('The instrument/channel label is at the upper left. The current scale is right-aligned beside it. The root note is right-aligned directly beneath it. The regular keyboard also shows the octave.')
add('<b>Channel 3 - Plaits:</b> model estimate, Harmonics/Timbre/Morph indicators and ADSR. Model names and chord labels are estimates until the FH-2 voltage range and Plaits settings are calibrated.')
add('<b>Channel 4 - Disting:</b> ADSR, last note, and Loop ON/OFF from channel-4 CC85. The sample-name field is intentionally removed. An unreceived loop value displays --.')
heading('Envelope drawing')
add('CC7 = Attack, CC1 = Decay, CC2 = Sustain, CC10 = Release. Sustain sets the held level. Zero Attack rises vertically; zero Decay falls vertically; a fully zero envelope is flat. The Release endpoint is pinned to the right edge. Unused width becomes sustain hold space, so even short envelopes fill the axis.')
add('Values are relative MIDI CC positions, not calibrated milliseconds or live audio measurements. The channel-3 and channel-4 views maintain separate value caches.','SmallGrid')
page('2 / Orbit - tracks and performance controls')
add('Orbit replaces ball mode. Four colored concentric rings represent four independent Euclidean tracks. They can use different lengths and drift against one another. The example below shows the startup hit/step settings.')
story.append(Rings());story.append(Spacer(1,10))
table([['Orbit control','Action'],['Top pads 0-3','Select tracks 1-4. Hold for 700 ms, then release, to randomize that track.'],['Bottom pads 4-7','Mute/unmute tracks 1-4. They flash on hits; muting releases a held note.'],['Small button 9','HITS: turn the wheel to change active steps. Zero hits is silent.'],['Small button 10','STEPS: set the selected track length from 1 to 16.'],['Small button 11','ROT: rotate the selected pattern.'],['Small button 12','NOTE. Press again for ROOT, again for SCALE, then back to NOTE.'],['Short wheel press/release','Arm/restart or pause local playback. It does not start or stop the Octatrack.'],['Hold wheel + turn','Adjust velocity. The external source controls tempo.'],['Hold wheel without turning, then release','Randomize all four tracks after the configured hold time.']])
add('Orbit inherits the MIDI channel, root, scale and octave selected in keyboard mode. Notes remain in that scale. Choose another MIDI channel by returning to keyboard mode. Track edits remain in RAM across mode switches; they reset when the profile reloads or power cycles.','SmallGrid')
page('3 / MIDI clock and transport')
add('<b>Orbit requires incoming MIDI Clock.</b> It has no internal tempo fallback. Screen refreshes never advance its musical steps.')
heading('Connect the clock source')
add('1. Enable MIDI Clock and transport transmission on the Octatrack or other master.\n<br/>2. Route those real-time messages to Grid through your existing MIDI routing. If using FH-2 USB hosting, confirm that its route passes Clock/Start/Continue/Stop to the Grid USB device as well as ordinary notes and CCs.\n<br/>3. Enter Orbit on VSN1, then start the master. Watch for SYNC and moving playheads.')
add('Clock is system real-time data and has no MIDI channel. The selected output channel controls the sequenced notes, not reception of clock.')
table([['Incoming message','Orbit response'],['Clock (248)','24 pulses per quarter note. One sixteenth-note step every six clock pulses.'],['Start (250)','Reset tracks to the beginning; step 1 sounds on the next Clock.'],['Continue (251)','Resume from the stopped position without resetting patterns.'],['Stop (252)','Stop immediately and release generated notes.'],['Clock disappears','After 750 ms without a previously received clock, stop and release notes. No free-running replacement clock is used.'],['Enter while master is already running','Join the next six-clock boundary. Keyboard mode observes transport without generating sequence notes.']])
heading('Read the status')
table([['Status','Meaning'],['SYNC','Orbit is playing and has received clock.'],['WAIT','Playback is armed but no Clock has arrived since arming.'],['PAUSE','Local playback is stopped.'],['LOST','Clock was received, then timed out. Restart/Continue the master or re-arm Orbit after restoring the route.']])
add('The VSN1 setup enables real-time reception on the four loaded Grid profiles. This profile does not generate outgoing MIDI Clock or transport. Verify the physical routing and timing on your hardware; simulation cannot verify an FH-2/USB connection.','SmallGrid')
page('4 / Banks, pickup, loop and maintenance')
table([['Control','Action'],['Middle PBF4 bottom page button','Switch PO16 between MIDI channels 1-4 and 5-8. Use this because the PO16 bottom button is covered by VSN1 in the stacked layout.'],['Left PBF4 bottom page button','Start the group screensaver. Active Orbit and held notes are protected.'],['Hold a PBF4 channel button','Use that channel\'s shifted PO16 CCs.'],['Double-tap left PBF4 rightmost button','Channel 4 CC85 toggles 127 ON / 0 OFF; VSN1 loop indicator follows. The first tap must be short and the next press within 300 ms. Map CC85 to Loop in the Disting preset.'],['Physical activity','Wake the group without notification loops.']])
heading('Normal controller mappings')
table([['Controller','Mapping'],['PO16 rows','Normal: CC7 / 1 / 2 / 10. Shifted: CC71 / 72 / 73 / 74. Columns use the selected 1-4 or 5-8 bank.'],['PBF4 pots','CC75; hold the matching channel button for CC77.'],['PBF4 faders','CC76. Left module covers channels 1-4; middle module 5-8.']])
add('Special PBF4 modes retain their existing mappings; the rows above describe normal mode. Incoming CCs update the target LEDs. After feedback, a bank change or a shift change, move the pot/fader through its target to catch the value before it sends. A value never received or initialized cannot be known at startup.','SmallGrid')
heading('Screensaver and settings')
add('After ten minutes without keyboard-mode activity, colored dots blink over black. Entry shows a black-only frame and every frame clears the background. In System -> Setup, adjust dot count/brightness, Disting Loop CC, Orbit velocity and randomization hold time. Press Store after editing settings. Store does not save live Orbit pattern edits back into the Lua profile.')
heading('Update and troubleshoot')
add('After source changes, rebuild the JSON bundles, then Clear -> Load -> Store the affected profiles. For a stopped Orbit, check WAIT/LOST, the master\'s Clock/transport output and real-time forwarding through the MIDI path. For loop control, map CC85 in Disting. For stale code or missing Lua, reload the complete JSON and check Grid Editor Debug.')
add('Basis: the community/recommended Orbit VSN1 profile (Ql1asJtLjEodc6GA02Ya), adapted to this rig. Original Lua is retained in references/orbit/. Official references: docs.intech.studio/wiki/more/midi-sync/ and docs.intech.studio/guides/grid/grid-ai/Grid-AI/. Host tests cover clock transport, note cleanup, pickup, UI budgets and controls; hardware verification remains required.','SmallGrid')
def furniture(canvas,doc):
 canvas.saveState();w,h=letter
 canvas.setFillColor(TEAL);canvas.rect(44,h-31,36,3,fill=1,stroke=0)
 canvas.setFont('Helvetica',8);canvas.setFillColor(GRAY);canvas.drawString(44,26,'GRID MODULES / MIDI-CLOCKED ORBIT')
 canvas.drawRightString(w-44,26,str(doc.page));canvas.restoreState()
doc=SimpleDocTemplate(str(OUT),pagesize=letter,rightMargin=44,leftMargin=44,topMargin=48,bottomMargin=43,title='Grid Modules User Guide',author='Cooper Scobey',subject='Grid profiles, keyboard, channel monitors and MIDI-clocked Orbit')
doc.build(story,onFirstPage=furniture,onLaterPages=furniture)
print(OUT)
import fitz
pdf=fitz.open(OUT);renders=ROOT/'tmp/pdfs';renders.mkdir(parents=True,exist_ok=True)
for i,page in enumerate(pdf):page.get_pixmap(matrix=fitz.Matrix(1.25,1.25)).save(renders/f'guide-{i+1}.png')
print('Pages:',len(pdf))
for i,page in enumerate(pdf):print(i+1,len(page.get_text()),page.get_text()[:60].replace('\n',' '))
