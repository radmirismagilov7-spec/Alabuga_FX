pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell
import Caelestia.Components
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.services

Item {
    id: root
    required property ShellScreen screen
    required property Item wallpaper

    readonly property bool shouldBeActive: Config.background.visualiser.enabled
    property real offset: shouldBeActive ? 0 : screen.height * 0.2
    opacity: shouldBeActive ? 1 : 0

    Item {
        id: wrapper
        anchors.fill: parent

        Loader {
            asynchronous: true
            anchors.fill: parent
            anchors.topMargin: root.offset
            anchors.bottomMargin: -root.offset
            active: root.opacity > 0

            sourceComponent: Item {
                id: scene
                ServiceRef { service: Audio.cava }

                anchors.fill: parent
                anchors.leftMargin: (ShellState.componentsFor(root.screen)?.bar?.exclusiveZone ?? 0)
                anchors.rightMargin: Config.border.thickness
                anchors.topMargin: Config.border.thickness
                anchors.bottomMargin: Config.border.thickness

                property var rawValues: Audio.cava.values
                property var smoothValues: new Array()
                property string waveSvg: ""
                property string echoWaveSvg: ""
                property string topWaveSvg: ""
                property string smokeBackSvg: ""
                property string smokeFrontSvg: ""
                property real waveTopY: height * 0.5
                property real topWaveBottomY: height * 0.22
                property real smokePhase: 0.0

                property real bassLevel: 0.0
                property real highLevel: 0.0
                property real shakeX: 0.0
                property real shakeY: 0.0
                property real lastSubBass: 0.0
                property real bassRollingAvg: 0.0
                property real fastBass: 0.0
                property real sideFlashAlpha: 0.0
                property real logoCharge: 0.0

                property real ultProgress: 0.0
                property real hitRingProg: 0.0
                property int ultCooldown: 0

                readonly property real logoCx: width * AlabugaFx.logoCx
                readonly property real logoCy: height * AlabugaFx.logoCy

                property real logoRecoilX: 0.0
                property real logoRecoilY: 0.0
                property real logoSquash: 1.0

                property var boardTracks: new Array()
                property var activePulses: new Array()
                property string staticBoardSvg: ""
                property string staticPadsSvg: ""
                property string staticChipsSvg: ""
                property string livePulsesSvg: ""
                property string liveHeadsSvg: ""

                property real rgbShiftX: 4.0
                property real rgbShiftY: 2.0
                property real overloadLife: 0.0
                property string overloadGlitchSvg: ""
                property string pixelSparksSvg: ""
                property var pixelSparkList: new Array()
                property int pulseCooldown: 0

                property string sparksSvg: ""
                property var particles: new Array()

                onWidthChanged: buildTenChannelBoard()
                onHeightChanged: buildTenChannelBoard()

                function makePad(cx, cy, r) {
                    return " M " + (cx - r).toFixed(1) + " " + cy.toFixed(1) +
                           " A " + r.toFixed(1) + " " + r.toFixed(1) + " 0 1 0 " + (cx + r).toFixed(1) + " " + cy.toFixed(1) +
                           " A " + r.toFixed(1) + " " + r.toFixed(1) + " 0 1 0 " + (cx - r).toFixed(1) + " " + cy.toFixed(1);
                }

                function makeChip(cx, cy, cw, ch) {
                    var x1 = cx - cw * 0.5;
                    var y1 = cy - ch * 0.5;
                    return " M " + x1.toFixed(1) + " " + y1.toFixed(1) +
                           " L " + (x1 + cw).toFixed(1) + " " + y1.toFixed(1) +
                           " L " + (x1 + cw).toFixed(1) + " " + (y1 + ch).toFixed(1) +
                           " L " + x1.toFixed(1) + " " + (y1 + ch).toFixed(1) + " Z";
                }

                function ptsToSvg(pts) {
                    var s = "M " + pts[0].x.toFixed(1) + " " + pts[0].y.toFixed(1);
                    for (var i = 1; i < pts.length; i++) s += " L " + pts[i].x.toFixed(1) + " " + pts[i].y.toFixed(1);
                    return s;
                }

                function buildTenChannelBoard() {
                    if (width <= 0 || height <= 0) return;
                    var w = width;
                    var h = height;
                    var tracks = new Array();
                    var baseSvg = "";
                    var padsSvg = "";
                    var chipsSvg = "";

                    var t1 = new Array({x: 0, y: h * 0.14}, {x: w * 0.14, y: h * 0.14}, {x: w * 0.24, y: h * 0.28}, {x: w * 0.34, y: h * 0.28}, {x: logoCx - 42, y: logoCy - 44});
                    var t2 = new Array({x: 0, y: h * 0.26}, {x: w * 0.10, y: h * 0.26}, {x: w * 0.17, y: h * 0.38}, {x: w * 0.31, y: h * 0.38}, {x: logoCx - 52, y: logoCy - 20});
                    var t3 = new Array({x: 0, y: h * 0.44}, {x: w * 0.18, y: h * 0.44}, {x: w * 0.25, y: h * 0.56}, {x: logoCx - 56, y: logoCy});
                    var t4 = new Array({x: 0, y: h * 0.62}, {x: w * 0.12, y: h * 0.62}, {x: w * 0.21, y: h * 0.72}, {x: w * 0.35, y: h * 0.72}, {x: logoCx - 46, y: logoCy + 22});
                    var t5 = new Array({x: w * 0.16, y: h}, {x: w * 0.16, y: h * 0.84}, {x: w * 0.27, y: h * 0.78}, {x: w * 0.38, y: h * 0.78}, {x: logoCx - 24, y: logoCy + 52});

                    var t6 = new Array({x: w, y: h * 0.14}, {x: w * 0.86, y: h * 0.14}, {x: w * 0.76, y: h * 0.28}, {x: w * 0.66, y: h * 0.28}, {x: logoCx + 42, y: logoCy - 44});
                    var t7 = new Array({x: w, y: h * 0.26}, {x: w * 0.90, y: h * 0.26}, {x: w * 0.83, y: h * 0.38}, {x: w * 0.69, y: h * 0.38}, {x: logoCx + 52, y: logoCy - 20});
                    var t8 = new Array({x: w, y: h * 0.44}, {x: w * 0.82, y: h * 0.44}, {x: w * 0.75, y: h * 0.56}, {x: logoCx + 56, y: logoCy});
                    var t9 = new Array({x: w, y: h * 0.62}, {x: w * 0.88, y: h * 0.62}, {x: w * 0.79, y: h * 0.72}, {x: w * 0.65, y: h * 0.72}, {x: logoCx + 46, y: logoCy + 22});
                    var t10 = new Array({x: w * 0.84, y: h}, {x: w * 0.84, y: h * 0.84}, {x: w * 0.73, y: h * 0.78}, {x: w * 0.62, y: h * 0.78}, {x: logoCx + 24, y: logoCy + 52});

                    tracks.push({pts: t1, side: -1}); tracks.push({pts: t2, side: -1});
                    tracks.push({pts: t3, side: -1}); tracks.push({pts: t4, side: -1});
                    tracks.push({pts: t5, side: -1}); tracks.push({pts: t6, side: 1});
                    tracks.push({pts: t7, side: 1});  tracks.push({pts: t8, side: 1});
                    tracks.push({pts: t9, side: 1});  tracks.push({pts: t10, side: 1});

                    for (var i = 0; i < tracks.length; i++) {
                        var pts = tracks[i].pts;
                        baseSvg += " " + ptsToSvg(pts);
                        var endP = pts[pts.length - 1];
                        var midP = pts[1];
                        padsSvg += makePad(endP.x, endP.y, 5.5) + makePad(midP.x, midP.y, 3.5);
                    }

                    baseSvg += " M 0 " + (h * 0.30).toFixed(1) + " L " + (w * 0.08).toFixed(1) + " " + (h * 0.30).toFixed(1) + " L " + (w * 0.13).toFixed(1) + " " + (h * 0.35).toFixed(1);
                    padsSvg += makePad(w * 0.13, h * 0.35, 4.5);
                    baseSvg += " M " + w.toFixed(1) + " " + (h * 0.30).toFixed(1) + " L " + (w * 0.92).toFixed(1) + " " + (h * 0.30).toFixed(1) + " L " + (w * 0.87).toFixed(1) + " " + (h * 0.35).toFixed(1);
                    padsSvg += makePad(w * 0.87, h * 0.35, 4.5);
                    baseSvg += " M 0 " + (h * 0.52).toFixed(1) + " L " + (w * 0.11).toFixed(1) + " " + (h * 0.52).toFixed(1) + " L " + (w * 0.15).toFixed(1) + " " + (h * 0.48).toFixed(1);
                    padsSvg += makePad(w * 0.15, h * 0.48, 4.5);
                    baseSvg += " M " + w.toFixed(1) + " " + (h * 0.52).toFixed(1) + " L " + (w * 0.89).toFixed(1) + " " + (h * 0.52).toFixed(1) + " L " + (w * 0.85).toFixed(1) + " " + (h * 0.48).toFixed(1);
                    padsSvg += makePad(w * 0.85, h * 0.48, 4.5);

                    chipsSvg += makeChip(w * 0.18, h * 0.44, 22, 14);
                    chipsSvg += makeChip(w * 0.82, h * 0.44, 22, 14);
                    chipsSvg += makeChip(w * 0.24, h * 0.28, 18, 12);
                    chipsSvg += makeChip(w * 0.76, h * 0.28, 18, 12);

                    boardTracks = tracks;
                    staticBoardSvg = baseSvg;
                    staticPadsSvg = padsSvg;
                    staticChipsSvg = chipsSvg;
                }

                function extractPulseSegment(pts, headProg, tailLen) {
                    var startP = Math.max(0.0, headProg - tailLen);
                    var endP = Math.min(1.0, headProg);
                    if (endP <= startP) return { svg: "", headX: pts[0].x, headY: pts[0].y };

                    var totalLen = 0;
                    var segLens = new Array();
                    for (var i = 0; i < pts.length - 1; i++) {
                        var dx = pts[i+1].x - pts[i].x;
                        var dy = pts[i+1].y - pts[i].y;
                        var l = Math.sqrt(dx*dx + dy*dy);
                        segLens.push(l);
                        totalLen += l;
                    }

                    var dStart = totalLen * startP;
                    var dEnd = totalLen * endP;
var acc = 0;
var svg = "";
var started = false;
var headX = pts[0].x;
var headY = pts[0].y;
for (var j = 0; j < segLens.length; j++) {
var sLen = segLens[j];
var nextAcc = acc + sLen;
if (nextAcc >= dStart && acc <= dEnd) {
var localT1 = Math.max(0.0, (dStart - acc) / sLen);
var localT2 = Math.min(1.0, (dEnd - acc) / sLen);
var x1 = pts[j].x + (pts[j+1].x - pts[j].x) * localT1;
var y1 = pts[j].y + (pts[j+1].y - pts[j].y) * localT1;
var x2 = pts[j].x + (pts[j+1].x - pts[j].x) * localT2;
var y2 = pts[j].y + (pts[j+1].y - pts[j].y) * localT2;
if (!started) {
svg += " M " + x1.toFixed(1) + " " + y1.toFixed(1);
started = true;
}
svg += " L " + x2.toFixed(1) + " " + y2.toFixed(1);
headX = x2;
headY = y2;
}
acc = nextAcc;
}
return { svg: svg, headX: headX, headY: headY };
}
function buildOverloadGlitch() {
var path = "";
for (var k = 0; k < 5; k++) {
var side = (Math.random() < 0.5) ? -48 : 48;
var x1 = logoCx + side + (Math.random() - 0.5) * 20;
var y1 = logoCy - 12 + (Math.random() - 0.5) * 65;
var x2 = x1 + (Math.random() - 0.5) * 75;
var y2 = y1 + (Math.random() - 0.5) * 75;
var mx = (x1 + x2) * 0.5 + (Math.random() - 0.5) * 35;
var my = (y1 + y2) * 0.5 + (Math.random() - 0.5) * 35;
path += " M " + x1.toFixed(1) + " " + y1.toFixed(1) + " L " + mx.toFixed(1) + " " + my.toFixed(1) + " L " + x2.toFixed(1) + " " + y2.toFixed(1);
}
return path;
}
function spawnPixelSparks(cx, cy, count) {
for (var s = 0; s < count; s++) {
if (pixelSparkList.length > 90) break;
var angle = Math.random() * Math.PI * 2;
var speed = 2.5 + Math.random() * 6.5;
pixelSparkList.push({
x: cx + (Math.random() - 0.5) * 35,
y: cy + (Math.random() - 0.5) * 35,
vx: Math.cos(angle) * speed,
vy: Math.sin(angle) * speed - 1.2,
size: (Math.random() < 0.6) ? 3.5 : 5.5,
life: 1.0
});
}
}
function triggerUltimate(w, h) {
for (var i = 0; i < boardTracks.length; i++) {
activePulses.push({ trackIdx: i, prog: 0.0, speed: 0.065, hitDone: false });
}
ultProgress = 0.01;
overloadLife = 1.0;
overloadGlitchSvg = buildOverloadGlitch();
spawnPixelSparks(logoCx, logoCy, 36);
logoCharge = 1.6;
logoSquash = 0.82;
sideFlashAlpha = 1.0;
alabugaQualities.triggerQuality();
}
function buildWavePath(pts, len, w, baseY) {
var d = "M 0 " + baseY.toFixed(1) + " L " + pts[0].x.toFixed(1) + " " + pts[0].y.toFixed(1);
for (var j = 1; j < len; j++) {
var midX = (pts[j - 1].x + pts[j].x) * 0.5;
var midY = (pts[j - 1].y + pts[j].y) * 0.5;
d += " Q " + pts[j - 1].x.toFixed(1) + " " + pts[j - 1].y.toFixed(1) + " " + midX.toFixed(1) + " " + midY.toFixed(1);
}
return d + " L " + pts[len - 1].x.toFixed(1) + " " + pts[len - 1].y.toFixed(1) + " L " + w.toFixed(1) + " " + baseY.toFixed(1) + " Z";
}
function buildSmokeLayer(w, h, phase, baseHeight, amp1, amp2) {
var steps = 28;
var stepX = w / steps;
var pts = new Array(steps + 1);
for (var s = 0; s <= steps; s++) {
var nx = s / steps;
var billow = Math.sin(nx * 7.5 + phase) * amp1 + Math.cos(nx * 14.0 - phase * 1.4) * amp2 + Math.sin(nx * 3.2 + phase * 0.5) * (amp1 * 0.8);
pts[s] = {x: s * stepX, y: h - baseHeight - billow};
}
return buildWavePath(pts, steps + 1, w, h);
}
onRawValuesChanged: {
var vals = rawValues;
var w = width;
var h = height;
if (!vals || vals.length < 4 || w <= 0 || h <= 0) return;
if (boardTracks.length === 0) buildTenChannelBoard();
if (pulseCooldown > 0) pulseCooldown--;
if (ultCooldown > 0) ultCooldown--;
if (smoothValues.length !== vals.length) {
smoothValues = vals.slice();
} else {
for (var k = 0; k < vals.length; k++) smoothValues[k] = smoothValues[k] * 0.78 + vals[k] * 0.22;
}
var half = vals.length >> 1;
var len = half << 1;
var step = w / (len - 1);
var maxH = h * 0.65;
var topMaxH = h * 0.21;
var gain = AlabugaFx.gain;
var minY = h;
var maxTopY = 0;
var pts = new Array(len);
var echoPts = new Array(len);
var topPts = new Array(len);
var subBassSum = 0;
var highSum = 0;
for (var i = 0; i < len; i++) {
var rawV = i < half ? vals[half - 1 - i] : vals[i - half];
var echoRawV = i < half ? smoothValues[half - 1 - i] : smoothValues[i - half];
if (i < 6) subBassSum += rawV;
if (Math.abs(i - half) < 8) highSum += rawV;
var normPos = (i / (len - 1)) * 2 - 1;
var absPos = Math.abs(normPos);
var sideBoost = 0.04 + 0.96 * Math.pow(absPos, 1.45);
var topSideBoost = Math.pow(Math.max(0, (absPos - 0.32) / 0.68), 1.8);
var boosted = Math.pow(Math.min(1.0, rawV * gain), 0.82);
var power = boosted * sideBoost;
var echoPower = Math.pow(Math.min(1.0, echoRawV * gain * 1.15), 0.82) * sideBoost;
var x = i * step;
var y = h - (power * maxH);
var ey = h - (echoPower * maxH);
var ty = Math.pow(Math.min(1.0, echoRawV * gain * 1.15), 0.82) * topSideBoost * topMaxH;
if (y < minY) minY = y;
if (ty > maxTopY) maxTopY = ty;
pts[i] = {x: x, y: y};
echoPts[i] = {x: x, y: ey};
topPts[i] = {x: x, y: ty};
}
var avgSub = Math.min(1.0, (subBassSum / 6.0) * 1.5);
var avgHigh = Math.min(1.0, (highSum / 16.0) * 1.8);
bassLevel = avgSub;
highLevel = avgHigh;
var lowBins = Math.min(10, vals.length);
                    var rawLowSum = 0;
                    for (var lb = 0; lb < lowBins; lb++) rawLowSum += vals[lb];
                    var punchSub = Math.min(1.0, (rawLowSum / Math.max(1, lowBins)) * AlabugaFx.gain);

                    fastBass = fastBass * 0.55 + punchSub * 0.45;
                    var deltaFromAvg = fastBass - bassRollingAvg;
                    var isRealDrop = (fastBass >= Math.max(0.55, AlabugaFx.dropThreshold)) && (deltaFromAvg >= 0.24) && (bassRollingAvg < fastBass * 0.68);

                    if (isRealDrop && ultCooldown === 0) {
                        triggerUltimate(w, h);
                        ultCooldown = 240;
                        bassRollingAvg = fastBass;
                    } else {
                        bassRollingAvg = bassRollingAvg * 0.965 + fastBass * 0.035;
                    }
if (ultProgress > 0 && ultProgress < 1.0) ultProgress = Math.min(1.0, ultProgress + 0.018);
else if (ultProgress >= 1.0) ultProgress = 0.0;

if (hitRingProg > 0 && hitRingProg < 1.0) hitRingProg = Math.min(1.0, hitRingProg + 0.042);
else if (hitRingProg >= 1.0) hitRingProg = 0.0;
var ultBoost = (ultProgress > 0) ? Math.sin(ultProgress * Math.PI) : 0.0;
smokePhase += 0.032 + avgSub * 0.045 + ultBoost * 0.08;
smokeBackSvg = buildSmokeLayer(w, h, smokePhase, h * 0.16 + avgSub * 25 + ultBoost * 30, 22, 12);
smokeFrontSvg = buildSmokeLayer(w, h, -smokePhase * 1.25 + 1.8, h * 0.10 + avgSub * 18 + ultBoost * 20, 16, 10);
logoRecoilX *= 0.80;
logoRecoilY *= 0.80;
logoSquash += (1.0 - logoSquash) * 0.22;
if (avgSub > 0.44 || ultBoost > 0.2 || overloadLife > 0.4) {
var shakeAmp = Math.max(0, (avgSub - 0.42) * 16.0) + ultBoost * 48.0 + overloadLife * 16.0;
shakeX = (Math.random() - 0.5) * shakeAmp;
shakeY = (Math.random() - 0.5) * shakeAmp;
} else { shakeX *= 0.65; shakeY *= 0.65; }
waveTopY = Math.min(minY, h - 20);
topWaveBottomY = Math.max(maxTopY, 20);
waveSvg = buildWavePath(pts, len, w, h);
echoWaveSvg = buildWavePath(echoPts, len, w, h);
topWaveSvg = buildWavePath(topPts, len, w, 0);
var maxParticles = ultBoost > 0 ? 130 : 75;
var speedMult = 1.0 + ultBoost * 1.8;
if (particles.length < maxParticles && (avgSub > 0.10 || avgHigh > 0.10 || ultBoost > 0) && Math.random() < 0.88) {
if (Math.random() < 0.55) {
var ox = 8 + Math.random() * (w * 0.42);
particles.push({ x: Math.random() < 0.5 ? ox : (w - ox), y: 6 + Math.random() * (h * 0.18), vy: (1.5 + Math.random() * 2.8 + avgSub * 2.0) * speedMult, vx: (Math.random() - 0.5) * 1.4, size: 1.6 + Math.random() * 3.0 + ultBoost * 1.5, life: 1.0 });
} else {
particles.push({ x: w * 0.5 + (Math.random() - 0.5) * (w * 0.85), y: h - 10 - Math.random() * 45, vy: -(1.6 + Math.random() * 3.0 + avgSub * 2.4) * speedMult, vx: (Math.random() - 0.5) * 1.3, size: 1.6 + Math.random() * 2.8 + ultBoost * 1.5, life: 1.0 });
}
}
var pStr = "";
for (var pIdx = particles.length - 1; pIdx >= 0; pIdx--) {
var pt = particles[pIdx];
pt.y += pt.vy;
pt.x += pt.vx + Math.sin(pt.y * 0.04) * 0.65;
pt.life -= 0.014;
if (pt.life <= 0) particles.splice(pIdx, 1);
else {
var r = pt.size * pt.life;
pStr += " M " + (pt.x - r).toFixed(1) + " " + pt.y.toFixed(1) + " L " + pt.x.toFixed(1) + " " + (pt.y - r * 1.6).toFixed(1) + " L " + (pt.x + r).toFixed(1) + " " + pt.y.toFixed(1) + " L " + pt.x.toFixed(1) + " " + (pt.y + r * 1.6).toFixed(1) + " Z";
}
}
sparksSvg = pStr;
var bassKick = (avgSub > 0.14) && ((avgSub - lastSubBass) > 0.01);
lastSubBass = avgSub;
if (bassKick) sideFlashAlpha = 0.85;
if (sideFlashAlpha > 0) sideFlashAlpha = Math.max(0, sideFlashAlpha - 0.09);
if (logoCharge > 0) logoCharge = Math.max(0, logoCharge - 0.03);
if (bassKick && pulseCooldown === 0 && boardTracks.length > 0) {
var count = 2 + (Math.random() < 0.4 ? 1 : 0);
for (var c = 0; c < count; c++) {
if (activePulses.length < 18) {
var rIdx = Math.floor(Math.random() * boardTracks.length);
activePulses.push({ trackIdx: rIdx, prog: 0.0, speed: 0.044 + Math.random() * 0.015, hitDone: false });
}
}
pulseCooldown = 8;
}
var pSvg = "";
var hSvg = "";
for (var ap = activePulses.length - 1; ap >= 0; ap--) {
var pulse = activePulses[ap];
pulse.prog += pulse.speed;
var tr = boardTracks[pulse.trackIdx];
var seg = extractPulseSegment(tr.pts, pulse.prog, 0.78);
pSvg += " " + seg.svg;
if (pulse.prog <= 1.05) {
hSvg += makePad(seg.headX, seg.headY, 4.5);
}
if (!pulse.hitDone && pulse.prog >= 1.0) {
pulse.hitDone = true;
var endPt = tr.pts[tr.pts.length - 1];
logoCharge = Math.min(1.6, logoCharge + 0.85);
logoRecoilX += (-tr.side) * 15.0;
logoRecoilY += 4.0;
logoSquash = 0.85;
hitRingProg = 0.01;
overloadLife = Math.max(overloadLife, 0.75);
overloadGlitchSvg = buildOverloadGlitch();
spawnPixelSparks(endPt.x, endPt.y, 10);
}
if (pulse.prog >= 1.85) {
activePulses.splice(ap, 1);
}
}
livePulsesSvg = pSvg;
liveHeadsSvg = hSvg;
var pxStr = "";
for (var pi = pixelSparkList.length - 1; pi >= 0; pi--) {
var sp = pixelSparkList[pi];
sp.x += sp.vx;
sp.y += sp.vy;
sp.vy += 0.18;
sp.life -= 0.045;
if (sp.life <= 0) pixelSparkList.splice(pi, 1);
else {
var sz = sp.size * sp.life;
pxStr += " M " + sp.x.toFixed(1) + " " + sp.y.toFixed(1) + " L " + (sp.x + sz).toFixed(1) + " " + sp.y.toFixed(1) + " L " + (sp.x + sz).toFixed(1) + " " + (sp.y + sz).toFixed(1) + " L " + sp.x.toFixed(1) + " " + (sp.y + sz).toFixed(1) + " Z";
}
}
pixelSparksSvg = pxStr;
rgbShiftX = (Math.random() - 0.5) * 12.0;
rgbShiftY = (Math.random() - 0.5) * 5.0;
if (overloadLife > 0) {
overloadLife = Math.max(0, overloadLife - 0.06);
if (Math.random() < 0.6) overloadGlitchSvg = buildOverloadGlitch();
}
}
Item {
anchors.fill: parent
x: scene.shakeX
y: scene.shakeY
scale: 1.0 + scene.bassLevel * 0.025 + (scene.ultProgress > 0 ? Math.sin(scene.ultProgress * Math.PI) * 0.095 : 0)
Rectangle {
anchors.fill: parent
color: scene.ultProgress > 0 && scene.ultProgress < 0.25 ? "#e879f9" : "#3b0764"
opacity: AlabugaFx.tintOpacity + scene.bassLevel * 0.05 + (scene.ultProgress > 0 && scene.ultProgress < 0.25 ? (0.25 - scene.ultProgress) * 1.1 : 0)
}
Rectangle {
anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom; width: parent.width * 0.28
opacity: (scene.bassLevel * 0.34) + (scene.sideFlashAlpha * 0.48)
gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0.0; color: "#f0abfc" } GradientStop { position: 0.35; color: "#9333ea" } GradientStop { position: 1.0; color: "transparent" } }
}
Rectangle {
anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom; width: parent.width * 0.28
opacity: (scene.bassLevel * 0.34) + (scene.sideFlashAlpha * 0.48)
gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0.0; color: "transparent" } GradientStop { position: 0.65; color: "#9333ea" } GradientStop { position: 1.0; color: "#f0abfc" } }
}
Rectangle {
anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; height: parent.height * 0.32
opacity: (scene.bassLevel * 0.22) + (scene.highLevel * 0.16)
gradient: Gradient { GradientStop { position: 0.0; color: "#9333ea" } GradientStop { position: 0.55; color: "#3b0764" } GradientStop { position: 1.0; color: "transparent" } }
}
Rectangle {
anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: parent.height * 0.35
opacity: scene.bassLevel * 0.45
gradient: Gradient { GradientStop { position: 0.0; color: "transparent" } GradientStop { position: 1.0; color: "#9333ea" } }
}
Shape {
anchors.fill: parent
opacity: 0.34 + scene.bassLevel * 0.20
preferredRendererType: Shape.CurveRenderer
ShapePath { strokeWidth: 2.2; strokeColor: "#9333ea"; fillColor: "transparent"; joinStyle: ShapePath.MiterJoin; PathSvg { path: scene.staticBoardSvg } }
ShapePath { strokeWidth: 2.0; strokeColor: "#d8b4fe"; fillColor: "#15072c"; PathSvg { path: scene.staticPadsSvg } }
ShapePath { strokeWidth: 1.8; strokeColor: "#f0abfc"; fillColor: "#2e1065"; PathSvg { path: scene.staticChipsSvg } }
}
Shape {
anchors.fill: parent
visible: scene.livePulsesSvg !== ""
preferredRendererType: Shape.CurveRenderer
ShapePath { strokeWidth: 12.0; strokeColor: Qt.rgba(0.85, 0.27, 0.94, 0.48); fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.MiterJoin; PathSvg { path: scene.livePulsesSvg } }
ShapePath { strokeWidth: 4.5; strokeColor: "#f0abfc"; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.MiterJoin; PathSvg { path: scene.livePulsesSvg } }
ShapePath { strokeWidth: 2.0; strokeColor: "#ffffff"; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.MiterJoin; PathSvg { path: scene.livePulsesSvg } }
ShapePath { strokeWidth: 0; fillColor: "#ffffff"; PathSvg { path: scene.liveHeadsSvg } }
}
Item {
anchors.fill: parent
visible: scene.overloadLife > 0
opacity: (Math.random() < 0.2) ? 0.15 : scene.overloadLife
Shape { x: -scene.rgbShiftX; y: -scene.rgbShiftY; width: parent.width; height: parent.height; preferredRendererType: Shape.CurveRenderer; ShapePath { strokeWidth: 2.0; strokeColor: "#00f5d4"; fillColor: "transparent"; joinStyle: ShapePath.MiterJoin; PathSvg { path: scene.overloadGlitchSvg } } }
Shape { x: scene.rgbShiftX; y: scene.rgbShiftY; width: parent.width; height: parent.height; preferredRendererType: Shape.CurveRenderer; ShapePath { strokeWidth: 2.0; strokeColor: "#ff2a85"; fillColor: "transparent"; joinStyle: ShapePath.MiterJoin; PathSvg { path: scene.overloadGlitchSvg } } }
Shape { anchors.fill: parent; preferredRendererType: Shape.CurveRenderer; ShapePath { strokeWidth: 1.5; strokeColor: "#ffffff"; fillColor: "transparent"; joinStyle: ShapePath.MiterJoin; PathSvg { path: scene.overloadGlitchSvg } } }
}
Shape {
anchors.fill: parent
visible: scene.pixelSparksSvg !== ""
preferredRendererType: Shape.CurveRenderer
ShapePath { strokeWidth: 0; fillColor: "#00f5d4"; PathSvg { path: scene.pixelSparksSvg } }
}
Shape {
anchors.fill: parent; opacity: 0.78; preferredRendererType: Shape.CurveRenderer
ShapePath {
strokeWidth: 1.8; strokeColor: "#f0abfc"
fillGradient: LinearGradient { x1: 0; y1: 0; x2: 0; y2: scene.topWaveBottomY; GradientStop { position: 0.0; color: "#1e1b4b" } GradientStop { position: 0.55; color: "#9333ea" } GradientStop { position: 1.0; color: "#f5d0fe" } }
PathSvg { path: scene.topWaveSvg }
}
ShapePath { strokeWidth: 0; fillColor: "#fae8ff"; PathSvg { path: scene.sparksSvg } }
}
Shape {
anchors.fill: parent; opacity: 0.48 + scene.bassLevel * 0.18; preferredRendererType: Shape.CurveRenderer
ShapePath {
strokeWidth: 0
fillGradient: LinearGradient { x1: 0; y1: scene.height * 0.75; x2: 0; y2: scene.height; GradientStop { position: 0.0; color: "#a855f7" } GradientStop { position: 0.5; color: "#581c87" } GradientStop { position: 1.0; color: "#0f0722" } }
PathSvg { path: scene.smokeBackSvg }
}
}
Shape {
anchors.fill: parent; opacity: 0.55; preferredRendererType: Shape.CurveRenderer
ShapePath {
strokeWidth: 1.8; strokeColor: "#e879f9"
fillGradient: LinearGradient { x1: 0; y1: scene.waveTopY; x2: 0; y2: scene.height; GradientStop { position: 0.0; color: "#c084fc" } GradientStop { position: 1.0; color: "transparent" } }
PathSvg { path: scene.echoWaveSvg }
}
}
Shape {
anchors.fill: parent; opacity: 0.96; preferredRendererType: Shape.CurveRenderer
ShapePath {
strokeWidth: 2.6; strokeColor: "#ffffff"
fillGradient: LinearGradient { x1: 0; y1: scene.waveTopY; x2: 0; y2: scene.height; GradientStop { position: 0.0; color: "#f5d0fe" } GradientStop { position: 0.35; color: "#9333ea" } GradientStop { position: 1.0; color: "#1e1b4b" } }
PathSvg { path: scene.waveSvg }
}
}
Shape {
anchors.fill: parent; opacity: 0.36 + scene.bassLevel * 0.16; preferredRendererType: Shape.CurveRenderer
ShapePath {
strokeWidth: 0
fillGradient: LinearGradient { x1: 0; y1: scene.height * 0.82; x2: 0; y2: scene.height; GradientStop { position: 0.0; color: "#e9d5ff" } GradientStop { position: 0.45; color: "#7e22ce" } GradientStop { position: 1.0; color: "#1e1b4b" } }
PathSvg { path: scene.smokeFrontSvg }
}
}
// Волна отдачи при каждом попадании импульса тока в логотип
Item {
visible: scene.hitRingProg > 0
x: scene.logoCx - width * 0.5 + scene.logoRecoilX; y: scene.logoCy - height * 0.5 + scene.logoRecoilY
width: 140 + 480 * scene.hitRingProg; height: width
opacity: (1.0 - scene.hitRingProg) * 0.85
Rectangle { anchors.fill: parent; radius: width * 0.5; color: "transparent"; border.width: 7 * (1.0 - scene.hitRingProg) + 1.5; border.color: "#f5d0fe" }
Rectangle { anchors.centerIn: parent; width: parent.width * 0.78; height: parent.height * 0.78; radius: width * 0.5; color: "transparent"; border.width: 3 * (1.0 - scene.hitRingProg) + 1; border.color: "#d946ef" }
}

Item {
visible: scene.ultProgress > 0
x: scene.logoCx - width * 0.5; y: scene.logoCy - height * 0.5
width: Math.max(scene.width, scene.height) * 1.75 * scene.ultProgress; height: width
opacity: 1.0 - scene.ultProgress
Rectangle { anchors.fill: parent; radius: width * 0.5; color: "transparent"; border.width: 22 * (1.0 - scene.ultProgress) + 3; border.color: "#ffffff" }
Rectangle { anchors.centerIn: parent; width: parent.width * 0.78; height: parent.height * 0.78; radius: width * 0.5; color: "transparent"; border.width: 12 * (1.0 - scene.ultProgress) + 2; border.color: "#f0abfc" }
Rectangle { anchors.centerIn: parent; width: parent.width * 0.55; height: parent.height * 0.55; radius: width * 0.5; color: "transparent"; border.width: 6 * (1.0 - scene.ultProgress) + 1; border.color: "#9333ea" }
}
                    
                    Item {
                        id: fxRadarSweep
                        visible: AlabugaFx.layers.radarSweep ?? true
                        x: scene.logoCx - width * 0.5 + scene.logoRecoilX
                        y: scene.logoCy - height * 0.5 + scene.logoRecoilY
                        width: 290
                        height: 290
                        rotation: (scene.smokePhase * (42 + scene.postDropLife * 65)) % 360
                        opacity: 0.30 + scene.bassLevel * 0.35 + scene.postDropLife * 0.25

                        Shape {
                            anchors.fill: parent
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                strokeWidth: 1.5
                                strokeColor: "#e879f9"
                                fillColor: "transparent"
                                PathAngleArc { centerX: 145; centerY: 145; radiusX: 136; radiusY: 136; startAngle: -45; sweepAngle: 45 }
                            }
                            ShapePath {
                                strokeWidth: 2.0
                                strokeColor: "#f5d0fe"
                                fillColor: "transparent"
                                PathSvg { path: "M 145 145 L 241 49" }
                            }
                        }
                    }

                    Item {
                        id: fxScanline
                        visible: AlabugaFx.layers.scanline ?? true
                        anchors.left: parent.left
                        anchors.right: parent.right
                        y: ((scene.smokePhase * 52) % Math.max(1, parent.height))
                        height: 28
                        opacity: 0.18 + scene.bassLevel * 0.20 + scene.postDropLife * 0.22

                        Rectangle {
                            anchors.fill: parent
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "transparent" }
                                GradientStop { position: 0.88; color: "#9333ea" }
                                GradientStop { position: 1.0; color: "#f5d0fe" }
                            }
                        }
                    }

                    Item {
                        id: fxRadialSpectrum
                        visible: AlabugaFx.layers.radialSpec ?? true
                        x: scene.logoCx - width * 0.5 + scene.logoRecoilX
                        y: scene.logoCy - height * 0.5 + scene.logoRecoilY
                        width: 260
                        height: 260
                        opacity: 0.45 + scene.bassLevel * 0.40

                        Repeater {
                            model: 24
                            Item {
                                anchors.fill: parent
                                rotation: index * 15
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    y: Math.max(2, 26 - ((scene.rawValues && scene.rawValues.length > 0) ? Math.min(1.0, scene.rawValues[index % scene.rawValues.length] * 1.4) : 0) * 24)
                                    width: 3
                                    height: 6 + ((scene.rawValues && scene.rawValues.length > 0) ? Math.min(1.0, scene.rawValues[index % scene.rawValues.length] * 1.4) : 0) * 24
                                    radius: 1.5
                                    color: (index % 2 === 0) ? "#f5d0fe" : "#e879f9"
                                }
                            }
                        }
                    }

                    Item {
                        id: fxCornerBrackets
                        visible: AlabugaFx.layers.brackets ?? true
                        anchors.fill: parent
                        anchors.margins: 18 - scene.bassLevel * 6
                        opacity: 0.36 + scene.bassLevel * 0.35 + scene.postDropLife * 0.25

                        Rectangle { anchors.left: parent.left; anchors.top: parent.top; width: 28; height: 2; color: "#e879f9" }
                        Rectangle { anchors.left: parent.left; anchors.top: parent.top; width: 2; height: 28; color: "#e879f9" }
                        Rectangle { anchors.right: parent.right; anchors.top: parent.top; width: 28; height: 2; color: "#e879f9" }
                        Rectangle { anchors.right: parent.right; anchors.top: parent.top; width: 2; height: 28; color: "#e879f9" }
                        Rectangle { anchors.left: parent.left; anchors.bottom: parent.bottom; width: 28; height: 2; color: "#e879f9" }
                        Rectangle { anchors.left: parent.left; anchors.bottom: parent.bottom; width: 2; height: 28; color: "#e879f9" }
                        Rectangle { anchors.right: parent.right; anchors.bottom: parent.bottom; width: 28; height: 2; color: "#e879f9" }
                        Rectangle { anchors.right: parent.right; anchors.bottom: parent.bottom; width: 2; height: 28; color: "#e879f9" }
                    }

                    
                    Item {
                        id: fxVignette
                        anchors.fill: parent
                        visible: AlabugaFx.layers.vignette ?? true
                        opacity: 0.34 + scene.bassLevel * 0.24 + scene.postDropLife * 0.14

                        Shape {
                            anchors.fill: parent
                            ShapePath {
                                strokeWidth: 0
                                fillGradient: RadialGradient {
                                    centerX: scene.width * 0.5
                                    centerY: scene.height * 0.5
                                    focalX: scene.width * 0.5
                                    focalY: scene.height * 0.5
                                    centerRadius: Math.max(scene.width, scene.height) * 0.64
                                    GradientStop { position: 0.0; color: "transparent" }
                                    GradientStop { position: 0.62; color: Qt.rgba(0.05, 0.01, 0.11, 0.18) }
                                    GradientStop { position: 1.0; color: Qt.rgba(0.03, 0.0, 0.08, 0.86) }
                                }
                                PathSvg {
                                    path: "M 0 0 L " + scene.width.toFixed(1) + " 0 L " + scene.width.toFixed(1) + " " + scene.height.toFixed(1) + " L 0 " + scene.height.toFixed(1) + " Z"
                                }
                            }
                        }
                    }

                    Shape {
                        id: fxWaveReflection
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: parent.height
                        visible: AlabugaFx.layers.waveReflection ?? true
                        opacity: 0.24 + scene.bassLevel * 0.16
                        preferredRendererType: Shape.CurveRenderer
                        transform: Scale {
                            origin.x: scene.width * 0.5
                            origin.y: scene.height
                            yScale: -0.24
                        }
                        ShapePath {
                            strokeWidth: 1.4
                            strokeColor: Qt.rgba(0.94, 0.67, 0.99, 0.55)
                            fillGradient: LinearGradient {
                                x1: 0; y1: scene.waveTopY
                                x2: 0; y2: scene.height
                                GradientStop { position: 0.0; color: "#c084fc" }
                                GradientStop { position: 1.0; color: "transparent" }
                            }
                            PathSvg { path: scene.waveSvg }
                        }
                    }

                    Item {
                        id: fxLogoSplit
                        readonly property real burst: (scene.ultProgress > 0 && scene.ultProgress < 0.45)
                            ? Math.sin((scene.ultProgress / 0.45) * Math.PI)
                            : Math.max(0, scene.overloadLife - 0.35)
                        visible: (AlabugaFx.layers.logoSplit ?? true) && burst > 0.02
                        x: scene.logoCx - width * 0.5 + scene.logoRecoilX
                        y: scene.logoCy - height * 0.5 + scene.logoRecoilY
                        width: 176
                        height: 176
                        scale: (0.96 + scene.bassLevel * 0.08 + scene.logoCharge * 0.14) * scene.logoSquash

                        Shape {
                            x: -22 * fxLogoSplit.burst
                            y: -5 * fxLogoSplit.burst
                            width: 176
                            height: 176
                            opacity: 0.68 * fxLogoSplit.burst
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                strokeWidth: 2.0
                                strokeColor: "#f5d0fe"
                                fillColor: Qt.rgba(0.91, 0.47, 0.98, 0.35)
                                PathSvg { path: "M 88 6 Q 134 38 172 90 L 140 112 Q 114 76 88 54 Q 62 76 36 112 L 4 90 Q 42 38 88 6 Z M 88 108 L 114 138 L 88 168 L 62 138 Z" }
                            }
                        }

                        Shape {
                            x: 22 * fxLogoSplit.burst
                            y: 5 * fxLogoSplit.burst
                            width: 176
                            height: 176
                            opacity: 0.68 * fxLogoSplit.burst
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                strokeWidth: 2.0
                                strokeColor: "#c084fc"
                                fillColor: Qt.rgba(0.35, 0.08, 0.62, 0.45)
                                PathSvg { path: "M 88 6 Q 134 38 172 90 L 140 112 Q 114 76 88 54 Q 62 76 36 112 L 4 90 Q 42 38 88 6 Z M 88 108 L 114 138 L 88 168 L 62 138 Z" }
                            }
                        }
                    }

                    Item {
                        id: fxGlitchSlices
                        readonly property real burst: (scene.ultProgress > 0 && scene.ultProgress < 0.5)
                            ? Math.sin((scene.ultProgress / 0.5) * Math.PI)
                            : Math.max(0, (scene.postDropLife - 0.65) * 2.2)
                        anchors.fill: parent
                        visible: (AlabugaFx.layers.glitchSlices ?? true) && burst > 0.04
                        opacity: 0.52 * burst

                        Repeater {
                            model: 5
                            Rectangle {
                                required property int index
                                x: Math.sin(scene.smokePhase * 19 + index * 3.7) * 34 * fxGlitchSlices.burst
                                y: ((Math.abs(Math.sin(scene.smokePhase * 11 + index * 2.13)) * 0.84) + 0.08) * scene.height
                                width: scene.width
                                height: (index % 2 === 0) ? 4 : 9
                                color: (index % 2 === 0)
                                    ? Qt.rgba(0.96, 0.82, 0.99, 0.32)
                                    : Qt.rgba(0.58, 0.20, 0.92, 0.28)
                            }
                        }
                    }

                    Item {
id: alabugaLogo
                        visible: AlabugaFx.layers.logo ?? true
x: scene.logoCx - width * 0.5 + scene.logoRecoilX; y: scene.logoCy - height * 0.5 + scene.logoRecoilY; width: 176; height: 176
opacity: 0.92 + Math.min(0.08, scene.logoCharge * 0.08)
scale: (0.96 + scene.bassLevel * 0.08 + scene.logoCharge * 0.14) * scene.logoSquash
Shape {
anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
ShapePath { strokeWidth: 11.0 + scene.logoCharge * 12.0; strokeColor: Qt.rgba(0.91, 0.47, 0.98, Math.min(0.95, 0.32 + scene.logoCharge * 0.55)); fillColor: "transparent"; joinStyle: ShapePath.MiterJoin; PathSvg { path: "M 88 6 Q 134 38 172 90 L 140 112 Q 114 76 88 54 Q 62 76 36 112 L 4 90 Q 42 38 88 6 Z M 88 108 L 114 138 L 88 168 L 62 138 Z" } }
ShapePath { strokeWidth: 1.0; strokeColor: "#f0abfc"; fillColor: "#2e1065"; PathSvg { path: "M 88 6 Q 105 18 121 31 L 88 54 L 55 31 Q 71 18 88 6 Z" } }
ShapePath { strokeWidth: 1.0; strokeColor: "#f5d0fe"; fillColor: "#7e22ce"; PathSvg { path: "M 55 31 L 88 54 Q 73 67 59 83 L 28 60 Q 41 44 55 31 Z" } }
ShapePath { strokeWidth: 1.0; strokeColor: "#f5d0fe"; fillColor: "#7e22ce"; PathSvg { path: "M 121 31 Q 135 44 148 60 L 117 83 Q 103 67 88 54 Z" } }
ShapePath { strokeWidth: 1.4; strokeColor: "#ffffff"; fillColor: "#d946ef"; PathSvg { path: "M 28 60 L 59 83 Q 47 97 36 112 L 4 90 Q 15 74 28 60 Z" } }
ShapePath { strokeWidth: 1.4; strokeColor: "#ffffff"; fillColor: "#d946ef"; PathSvg { path: "M 148 60 Q 161 74 172 90 L 140 112 Q 129 97 117 83 Z" } }
ShapePath { strokeWidth: 1.6; strokeColor: "#ffffff"; fillColor: "#fae8ff"; PathSvg { path: "M 88 106 L 114 139 L 88 168 L 62 139 Z" } }
}
}

                    

Item {
anchors.fill: parent
opacity: 0.42 + scene.bassLevel * 0.45
Item {
x: 34; y: parent.height * 0.34 - Math.sin(scene.smokePhase * 0.8) * 14
scale: 0.95 + scene.bassLevel * 0.12
Rectangle { x: 0; y: 0; width: 16; height: 16; color: Qt.rgba(0.66, 0.20, 0.92, 0.45); border.width: 1.5; border.color: "#f0abfc"; radius: 2 }
Rectangle { x: 14; y: 14; width: 16; height: 16; color: Qt.rgba(0.85, 0.27, 0.94, 0.55); border.width: 1.5; border.color: "#ffffff"; radius: 2 }
Rectangle { x: 28; y: 28; width: 14; height: 14; color: Qt.rgba(0.58, 0.20, 0.92, 0.35); border.width: 1.2; border.color: "#e879f9"; radius: 2 }
}
Item {
x: parent.width - 78; y: parent.height * 0.28 + Math.cos(scene.smokePhase * 0.8) * 14
scale: 0.95 + scene.bassLevel * 0.12
Rectangle { x: 28; y: 0; width: 16; height: 16; color: Qt.rgba(0.66, 0.20, 0.92, 0.45); border.width: 1.5; border.color: "#f0abfc"; radius: 2 }
Rectangle { x: 14; y: 14; width: 16; height: 16; color: Qt.rgba(0.85, 0.27, 0.94, 0.55); border.width: 1.5; border.color: "#ffffff"; radius: 2 }
Rectangle { x: 0; y: 28; width: 14; height: 14; color: Qt.rgba(0.58, 0.20, 0.92, 0.35); border.width: 1.2; border.color: "#e879f9"; radius: 2 }
}
}
Item {
anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.bottomMargin: 8; height: 18; clip: true
opacity: 0.38 + scene.bassLevel * 0.35
Text {
anchors.verticalCenter: parent.verticalCenter
text: "ОЭЗ «АЛАБУГА»  //  АЛАБУГА ПОЛИТЕХ  //  МЫ ДЕЛАЕМ РЕЗУЛЬТАТ  //  ПОНЯТИЙНОСТЬ И ДИСЦИПЛИНА  //  ЛИДЕРЫ ПРОМЫШЛЕННОСТИ  //  НЕТ НИЧЕГО НЕВОЗМОЖНОГО  //  ОЭЗ «АЛАБУГА»  //  АЛАБУГА ПОЛИТЕХ  //  МЫ ДЕЛАЕМ РЕЗУЛЬТАТ  //  ПОНЯТИЙНОСТЬ И ДИСЦИПЛИНА  //  ЛИДЕРЫ ПРОМЫШЛЕННОСТИ  //  НЕТ НИЧЕГО НЕВОЗМОЖНОГО"
color: "#f5d0fe"; font.pixelSize: 10; font.weight: Font.Bold; font.letterSpacing: 3
x: -((scene.smokePhase * 28) % (width * 0.5))
}
}
Item {
anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 22; height: 44
opacity: 0.45 + scene.bassLevel * 0.35
Column {
anchors.left: parent.left; anchors.top: parent.top; spacing: 2
Text { text: "ОЭЗ «АЛАБУГА»  //  АЛАБУГА ПОЛИТЕХ"; color: "#f5d0fe"; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 3 }
Text { text: "ОЭЗ №1 В ЕВРОПЕ  •  " + (scene.ultProgress > 0 ? "МАКСИМАЛЬНЫЙ ТЕМП [УЛЬТА]" : "ПОНЯТИЙНЫЙ ПОДХОД"); color: "#d8b4fe"; font.pixelSize: 10; font.letterSpacing: 2 }
}
Column {
anchors.right: parent.right; anchors.top: parent.top; spacing: 3
Text { anchors.right: parent.right; text: "ТЕМП РАБОТЫ: " + Math.round(scene.bassLevel * 100) + "%"; color: "#f5d0fe"; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 3 }
Rectangle {
anchors.right: parent.right; width: 170; height: 4; radius: 2; color: Qt.rgba(0.35, 0.10, 0.55, 0.45)
Rectangle { anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom; width: parent.width * Math.min(1.0, scene.bassLevel); radius: 2; color: scene.ultProgress > 0 ? "#ffffff" : "#e879f9" }
}
}
}
Text {
anchors.left: parent.left; anchors.leftMargin: 32; anchors.bottom: parent.bottom; anchors.bottomMargin: 255
text: "«ДЕРЖИ ТЕМП!»"; color: "#ffffff"; font.pixelSize: 15; font.weight: Font.Bold; font.letterSpacing: 3
style: Text.Outline; styleColor: "#7e22ce"
opacity: scene.ultProgress > 0 ? Math.sin(scene.ultProgress * Math.PI) : 0.0
scale: 0.9 + (scene.ultProgress > 0 ? Math.sin(scene.ultProgress * Math.PI) * 0.2 : 0.0)
}
Text {
anchors.right: parent.right; anchors.rightMargin: 32; anchors.bottom: parent.bottom; anchors.bottomMargin: 255
text: "«ДЕЛАЙ РЕЗУЛЬТАТ!»"; color: "#ffffff"; font.pixelSize: 15; font.weight: Font.Bold; font.letterSpacing: 3
style: Text.Outline; styleColor: "#7e22ce"
opacity: scene.ultProgress > 0 ? Math.sin(scene.ultProgress * Math.PI) : 0.0
scale: 0.9 + (scene.ultProgress > 0 ? Math.sin(scene.ultProgress * Math.PI) * 0.2 : 0.0)
}
Item {
id: alabugaQualities
                        visible: AlabugaFx.layers.phrases ?? true
anchors.fill: parent
readonly property var qualitiesList: new Array("ОТВЕТСТВЕННОСТЬ", "ПОНЯТИЙНОСТЬ", "ОТКРЫТОСТЬ", "ДИСЦИПЛИНА", "ПРОФЕССИОНАЛИЗМ", "РАБОТА НА РЕЗУЛЬТАТ", "ЛИДЕРСТВО", "КОМАНДНАЯ РАБОТА", "ГИБКОСТЬ", "ИННОВАЦИОННОСТЬ", "ДЕЛАЙ РЕЗУЛЬТАТ", "ДЕРЖИ ТЕМП", "АЛАБУГА ПОЛИТЕХ", "ЛИДЕРЫ РОССИИ", "ВЫЗОВ ПРИНЯТ", "НЕ ИЩИ ОПРАВДАНИЙ", "ДУМАЙ КАК ЛИДЕР", "БЕЗ ПОНЯТИЙНОСТИ НЕТ РЕЗУЛЬТАТА")
property int currentIdx: 0
property var recentHistory: new Array()
property bool shown: false
property real posX: 0.16
property real posY: 0.24
property int bassCooldown: 0
Connections {
target: scene
function onBassLevelChanged() {
if (alabugaQualities.bassCooldown > 0) { alabugaQualities.bassCooldown--; return; }
if (!alabugaQualities.shown && scene.bassLevel > 0.36 && Math.random() < 0.35) {
alabugaQualities.triggerQuality();
alabugaQualities.bassCooldown = 65;
}
}
}
Text {
x: alabugaQualities.posX * (parent.width - width)
y: alabugaQualities.posY * (parent.height - height)
text: alabugaQualities.qualitiesList[alabugaQualities.currentIdx]
color: "#f5d0fe"
font.pixelSize: 22; font.weight: Font.Bold; font.letterSpacing: 7
style: Text.Outline; styleColor: Qt.rgba(0.45, 0.10, 0.75, 0.60)
opacity: alabugaQualities.shown ? (0.24 + scene.bassLevel * 0.22) : 0.0
scale: alabugaQualities.shown ? (0.96 + scene.bassLevel * 0.09) : 0.88
Behavior on opacity { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
Behavior on scale { NumberAnimation { duration: 140 } }
}
Timer { id: hideQualityTimer; interval: 2200; onTriggered: alabugaQualities.shown = false }
function triggerQuality() {
var candidates = new Array();
for (var i = 0; i < qualitiesList.length; i++) if (recentHistory.indexOf(i) === -1) candidates.push(i);
if (candidates.length === 0) candidates = new Array(0);
var chosen = candidates[Math.floor(Math.random() * candidates.length)];
currentIdx = chosen;
var hist = recentHistory.slice(); hist.push(chosen);
if (hist.length > 11) hist.shift();
recentHistory = hist;
posX = (Math.random() < 0.5) ? (0.06 + Math.random() * 0.22) : (0.72 + Math.random() * 0.22);
posY = 0.16 + Math.random() * 0.42;
shown = true; hideQualityTimer.restart();
}
}
Item {
id: toastLeftEasterEgg
                        visible: AlabugaFx.layers.leftBoss ?? true
anchors.left: parent.left; anchors.leftMargin: 36; width: 210; height: 245
property bool shown: false
y: shown ? (parent.height - height) : (parent.height + 30)
opacity: shown ? (0.88 + scene.bassLevel * 0.12) : 0.0
scale: shown ? (0.98 + scene.bassLevel * 0.06) : 0.90
Behavior on y { NumberAnimation { duration: 480; easing.type: Easing.OutBack } }
Behavior on opacity { NumberAnimation { duration: 350 } }
Behavior on scale { NumberAnimation { duration: 150 } }
Rectangle {
anchors.centerIn: parent; width: parent.width * 1.15; height: parent.height * 1.1; radius: width * 0.5
opacity: 0.45 + scene.bassLevel * 0.35
gradient: Gradient { GradientStop { position: 0.0; color: "#d946ef" } GradientStop { position: 0.55; color: "#581c87" } GradientStop { position: 1.0; color: "transparent" } }
}
Image { anchors.fill: parent; source: Qt.resolvedUrl("../../assets/fomina_boss.png"); fillMode: Image.PreserveAspectFit; smooth: true; cache: false }
Timer { interval: 18000 + Math.random() * 10000; running: true; repeat: true; onTriggered: { toastLeftEasterEgg.shown = true; hideLeftTimer.restart(); } }
Connections { target: scene; function onUltProgressChanged() { if (scene.ultProgress > 0.01 && scene.ultProgress < 0.12 && !toastLeftEasterEgg.shown) { toastLeftEasterEgg.shown = true; hideLeftTimer.restart(); } } }
Timer { id: hideLeftTimer; interval: 3000; onTriggered: toastLeftEasterEgg.shown = false }
}
Item {
id: toastEasterEgg
                        visible: AlabugaFx.layers.rightBoss ?? true
anchors.right: parent.right; anchors.rightMargin: 24; width: 230; height: 265
property bool shown: false
y: shown ? (parent.height - height) : (parent.height + 30)
opacity: shown ? (0.90 + scene.bassLevel * 0.10) : 0.0
scale: shown ? (0.98 + scene.bassLevel * 0.06) : 0.90
Behavior on y { NumberAnimation { duration: 480; easing.type: Easing.OutBack } }
Behavior on opacity { NumberAnimation { duration: 350 } }
Behavior on scale { NumberAnimation { duration: 150 } }
Rectangle {
anchors.centerIn: parent; width: parent.width * 1.15; height: parent.height * 1.1; radius: width * 0.5
opacity: 0.45 + scene.bassLevel * 0.35
gradient: Gradient { GradientStop { position: 0.0; color: "#d946ef" } GradientStop { position: 0.55; color: "#581c87" } GradientStop { position: 1.0; color: "transparent" } }
}
Image { anchors.fill: parent; source: Qt.resolvedUrl("../../assets/alabuga_boss2.png"); fillMode: Image.PreserveAspectFit; smooth: true; cache: false }
Timer { interval: 14000 + Math.random() * 8000; running: true; repeat: true; onTriggered: { toastEasterEgg.shown = true; hideTimer.restart(); } }
Connections { target: scene; function onUltProgressChanged() { if (scene.ultProgress > 0.01 && scene.ultProgress < 0.12 && !toastEasterEgg.shown) { toastEasterEgg.shown = true; hideTimer.restart(); } } }
Timer { id: hideTimer; interval: 3000; onTriggered: toastEasterEgg.shown = false }
}
}
Behavior on anchors.leftMargin { Anim {} }
}
}
}
Behavior on offset { Anim {} }
Behavior on opacity { Anim { type: Anim.DefaultEffects } }
}
