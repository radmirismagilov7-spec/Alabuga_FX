pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string configPath: Quickshell.env("HOME") + "/.config/caelestia/alabuga_fx.json"

    property real logoCx: 0.498
    property real logoCy: 0.600
    property real gain: 1.42
    property real dropThreshold: 0.42
    property real postDropDecay: 0.0016
    property real tintOpacity: 0.16
    property bool panelOpen: false

    property var layers: ({
        logo: true,
        board: true,
        pulses: true,
        phrases: true,
        rightBoss: true,
        leftBoss: true,
        ticker: true,
        hud: true,
        steps: true,
        radarSweep: true,
        scanline: true,
        radialSpec: true,
        brackets: true,
        logoSplit: true,
        glitchSlices: true,
        vignette: true,
        waveReflection: true
    })

    FileView {
        id: store
        path: root.configPath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const cfg = JSON.parse(text());
                if (cfg.logoCx !== undefined) root.logoCx = cfg.logoCx;
                if (cfg.logoCy !== undefined) root.logoCy = cfg.logoCy;
                if (cfg.gain !== undefined) root.gain = cfg.gain;
                if (cfg.dropThreshold !== undefined) root.dropThreshold = cfg.dropThreshold;
                if (cfg.postDropDecay !== undefined) root.postDropDecay = cfg.postDropDecay;
                if (cfg.tintOpacity !== undefined) root.tintOpacity = cfg.tintOpacity;
                if (cfg.layers) root.layers = Object.assign({}, root.layers, cfg.layers);
            } catch (e) {}
        }
    }

    function save(): void {
        store.setText(JSON.stringify({
            logoCx: root.logoCx,
            logoCy: root.logoCy,
            gain: root.gain,
            dropThreshold: root.dropThreshold,
            postDropDecay: root.postDropDecay,
            tintOpacity: root.tintOpacity,
            layers: root.layers
        }, null, 2));
    }

    IpcHandler {
        target: "alabugaFx"
        function toggle(): void {
            root.panelOpen = !root.panelOpen;
        }
    }
}
