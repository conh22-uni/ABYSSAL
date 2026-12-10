
(
// ============================================================
// ABYSSAL
// Procedural underwater soundscape
//
// Physical Arduino potentiometer controls depth.
//
// Depth controls:
// - Continuous drone
// - Ambient underwater current
// - Procedural deep calls
// - Frequency-modulated creatures
// - GUI slider and zone labels
// - RGB LED feedback
//
// DEPTH ZONES:
// 0.00 - 0.24 = SURFACE
// 0.25 - 0.49 = TWILIGHT
// 0.50 - 0.74 = MIDNIGHT
// 0.75 - 1.00 = ABYSS
//
// AI attribution:
// Developed iteratively with ChatGPT assistance.
// Hardware testing, integration and project decisions
// are performed and evaluated by the author.
// ============================================================


// ------------------------------------------------------------
// 1. VARIABLES AND CLEANUP
// ------------------------------------------------------------

var synth, current, window, slider, label, zoneLabel, routine;

// Stop previous Arduino reader.
if(~arduinoReader.notNil) {
    ~arduinoReader.stop;
};

// Close previous serial connection.
if(~arduino.notNil and: { ~arduino.isOpen }) {
    ~arduino.close;
};

// Shared depth value.
~depth = 0.0;

// Track the last LED zone.
~lastLedZone = nil;


// ------------------------------------------------------------
// 2. BOOT AUDIO SERVER
// ------------------------------------------------------------

s.boot;


// ------------------------------------------------------------
// 3. MAIN UNDERWATER DRONE
// ------------------------------------------------------------

SynthDef(\abyssDrone, {

    var d, cutoff, volume, sound;

    d = Lag.kr(\depth.kr(0), 0.4);

    // Higher frequencies disappear with increasing depth.
    cutoff = LinExp.kr(d, 0, 1, 12000, 100);

    // Overall volume decreases with depth.
    volume = LinLin.kr(d, 0, 1, 1, 0.12);

    // Two slightly detuned oscillator pairs.
    sound =
        SinOsc.ar([110, 111], 0, 0.35) +
        SinOsc.ar([220, 221], 0, 0.15);

    sound = LPF.ar(sound, cutoff);

    Out.ar(0, sound * volume * 0.7);

}).add;


// ------------------------------------------------------------
// 4. PROCEDURAL DEEP CALLS
// ------------------------------------------------------------

SynthDef(\deepCall, {

    var d, freq, env, source;
    var cutoff, mix, room, damp;
    var stereo, wet, pan;

    d = Lag.kr(\depth.kr(0), 0.4);

    freq = Rand(250, 900);

    env = EnvGen.kr(
        Env.perc(0.4, 3.5),
        doneAction: 2
    );

    source =
        SinOsc.ar(freq) +
        SinOsc.ar(freq * 0.5, 0, 0.3);

    source = source * env;

    cutoff = LinExp.kr(d, 0, 1, 3000, 250);

    source = LPF.ar(source, cutoff);

    pan = Rand(-1, 1);

    stereo = Pan2.ar(source, pan);

    mix = LinLin.kr(d, 0, 1, 0.15, 0.65);
    room = LinLin.kr(d, 0, 1, 0.3, 0.95);
    damp = LinLin.kr(d, 0, 1, 0.4, 0.9);

    wet = FreeVerb2.ar(
        stereo[0],
        stereo[1],
        mix,
        room,
        damp
    );

    Out.ar(0, wet * 0.35);

}).add;


// ------------------------------------------------------------
// 5. FREQUENCY MODULATED DEEP CREATURES
// ------------------------------------------------------------

SynthDef(\abyssFM, {

    var d, fundamental, modRatio;
    var modulator, carrier, env, source;
    var cutoff, pan, mix, room, damp;
    var stereo, wet;

    d = Lag.kr(\depth.kr(0), 0.4);

    fundamental = Rand(90, 220);
    modRatio = Rand(1.5, 5);

    modulator = SinOsc.ar(
        fundamental * modRatio,
        0,
        fundamental * Rand(1, 6)
    );

    carrier = SinOsc.ar(
        fundamental + modulator
    );

    env = EnvGen.kr(
        Env.perc(0.8, Rand(3, 7)),
        doneAction: 2
    );

    source =
        carrier +
        SinOsc.ar(fundamental * 0.5, 0, 0.25);

    source = source * env;

    cutoff = LinExp.kr(d, 0, 1, 12000, 35);

    source = LPF.ar(source, cutoff);

    pan = Rand(-1, 1);

    stereo = Pan2.ar(source, pan);

    mix = LinLin.kr(d, 0, 1, 0.25, 0.75);
    room = LinLin.kr(d, 0, 1, 0.4, 0.95);
    damp = LinLin.kr(d, 0, 1, 0.4, 0.9);

    wet = FreeVerb2.ar(
        stereo[0],
        stereo[1],
        mix,
        room,
        damp
    );

    Out.ar(0, wet * 0.25);

}).add;


// ------------------------------------------------------------
// 6. CONTINUOUS AMBIENT UNDERWATER CURRENT
// ------------------------------------------------------------

SynthDef(\abyssCurrent, {

    var d, cutoff, movement, amplitude;
    var pink, brown, source;
    var pan, stereo, wet;

    // Smooth changes in depth.
    d = Lag.kr(\depth.kr(0), 0.8);

    // Ambient texture becomes darker with depth.
    cutoff = LinExp.kr(d, 0, 1, 6500, 700);

    // Slow random movement creates evolving texture.
    movement = LFNoise2.kr(0.08).range(0.75, 1.0);

    // Ambient intensity changes with depth.
    amplitude = LinLin.kr(d, 0, 1, 0.7, 1.0);

    // Higher-frequency water texture.
    pink = LPF.ar(
        PinkNoise.ar(0.08),
        cutoff * LFNoise2.kr(0.04).range(0.85, 1.15)
    );

    // Lower-frequency underlying texture.
    brown = LPF.ar(
        BrownNoise.ar(0.025),
        cutoff * 0.35
    );

    source = (pink + brown) * movement * amplitude;

    // Slow stereo movement.
    pan = LFNoise2.kr(0.025).range(-0.65, 0.65);

    stereo = Pan2.ar(source, pan);

    // Spacious underwater ambience.
    wet = FreeVerb2.ar(
        stereo[0],
        stereo[1],
        0.35,
        0.85,
        0.7
    );

    Out.ar(0, wet * 0.5);

}).add;


// ------------------------------------------------------------
// 7. START MAIN SYSTEM
// ------------------------------------------------------------

Routine({

    // Wait for all SynthDefs to register.
    s.sync;

    // Start the continuous drone.
    synth = Synth(\abyssDrone, [
        \depth, ~depth
    ]);

    // Start the continuous ambient current.
    current = Synth(\abyssCurrent, [
        \depth, ~depth
    ]);


    // --------------------------------------------------------
    // 8. SHARED DEPTH CONTROL FUNCTION
    // --------------------------------------------------------

    ~setDepth = { |value, updateSlider = false|

        var zone;

        // Keep depth within 0.0 - 1.0.
        ~depth = value.clip(0, 1);

        // Update both continuous sound generators.
        synth.set(\depth, ~depth);
        current.set(\depth, ~depth);


        // Determine the current depth zone.
        zone = if(~depth < 0.25, {
            0
        }, {
            if(~depth < 0.5, {
                1
            }, {
                if(~depth < 0.75, {
                    2
                }, {
                    3
                })
            })
        });


        // ----------------------------------------------------
        // 9. RGB LED FEEDBACK
        // ----------------------------------------------------

        // Send commands only when entering a new zone.
        if(
            ~arduino.notNil and: {
                ~arduino.isOpen
            }
        ) {

            if(~lastLedZone != zone) {

                // ASCII 48-51 represent characters 0-3.
                ~arduino.put(48 + zone);

                ~lastLedZone = zone;
            };
        };


        // ----------------------------------------------------
        // 10. GUI UPDATES
        // ----------------------------------------------------

        {
            var zoneName;

            zoneName = if(~depth < 0.25, {
                "SURFACE"
            }, {
                if(~depth < 0.5, {
                    "TWILIGHT"
                }, {
                    if(~depth < 0.75, {
                        "MIDNIGHT"
                    }, {
                        "ABYSS"
                    })
                })
            });

            if(label.notNil) {

                label.string =
                    "DEPTH: " ++
                    (~depth * 100).round.asString ++
                    "%";
            };

            if(zoneLabel.notNil) {

                zoneLabel.string =
                    "ZONE: " ++ zoneName;
            };

            // Keep GUI synchronised with Arduino.
            if(updateSlider and: { slider.notNil }) {
                slider.value_(~depth);
            };

        }.defer;

    };


    // --------------------------------------------------------
    // 11. CREATE GUI
    // --------------------------------------------------------

    {

        window = Window(
            "ABYSSAL | Depth Control",
            Rect(400, 300, 420, 180)
        );

        label = StaticText(
            window,
            Rect(20, 15, 380, 30)
        );

        label.string = "DEPTH: 0%";
        label.align = \center;
        label.font = Font("Arial", 18);

        zoneLabel = StaticText(
            window,
            Rect(20, 50, 380, 25)
        );

        zoneLabel.string = "ZONE: SURFACE";
        zoneLabel.align = \center;
        zoneLabel.font = Font("Arial", 14);

        slider = Slider(
            window,
            Rect(30, 95, 360, 25)
        );

        slider.value = ~depth;

        slider.action_({ |view|

            ~setDepth.(view.value, false);

        });

        window.front;

    }.defer;


    // --------------------------------------------------------
    // 12. PROCEDURAL SOUND EVENT GENERATION
    // --------------------------------------------------------

    routine = Routine({

        var waitTime;

        loop {

            // Deeper environments have longer event intervals.
            waitTime = ~depth.linlin(
                0, 1,
                3, 15
            );

            // Deep calls become less frequent with depth.
            if(
                1.0.rand > (~depth * 0.65)
            ) {

                Synth(\deepCall, [
                    \depth, ~depth
                ]);

            };

            // FM creatures emerge below the twilight zone.
            if(
                (~depth > 0.3) and: {
                    1.0.rand <
                    ~depth.linlin(0.3, 1, 0.15, 0.8)
                }
            ) {

                Synth(\abyssFM, [
                    \depth, ~depth
                ]);

            };

            waitTime.wait;

        };

    }).play;


    // --------------------------------------------------------
    // 13. CONNECT TO ARDUINO
    // --------------------------------------------------------

    // Arduino uses COM12 at 9600 baud.
    // Arduino IDE and Serial Monitor must be closed.

    ~arduino = SerialPort.new(
        "COM12",
        9600
    );


    // --------------------------------------------------------
    // 14. READ POTENTIOMETER DATA
    // --------------------------------------------------------

    ~arduinoReader = Routine({

        var line = "";
        var byte;
        var reading;

        loop {

            byte = ~arduino.next;

            if(byte.notNil) {

                // Arduino Serial.println ends with newline.
                if(byte == 10) {

                    if(line.size > 0) {

                        reading = line.asInteger;

                        // Convert 0-1023 to 0.0-1.0.
                        ~setDepth.(
                            reading.clip(0, 1023) / 1023,
                            true
                        );

                    };

                    line = "";

                } {

                    // Ignore carriage return.
                    if(byte != 13) {

                        line = line ++ byte.asAscii;

                    };

                };

            };

            0.001.wait;

        };

    }).play;

}).play;

)