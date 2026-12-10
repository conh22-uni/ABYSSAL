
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
// AI-GENERATED / AI-ASSISTED:
// SuperCollider code structure and synthesis routines were drafted
// with ChatGPT and refined through iterative troubleshooting.
// USER-DESIGNED / USER-TESTED:
// The underwater-depth concept and physical control idea originated
// with me. I assembled and tested the Arduino
// circuit, evaluated the sound by listening, and chose which
// suggested changes and features to keep.
// ============================================================


// ------------------------------------------------------------
// AI-ASSISTED: Shared variables and cleanup logic were drafted with
// ChatGPT to support repeated runs without leaving old routines or
// serial connections active.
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
// AI-GENERATED: Basic SuperCollider server startup instruction.
// 2. BOOT AUDIO SERVER
// ------------------------------------------------------------

s.boot;


// ------------------------------------------------------------
// AI-GENERATED / AI-ASSISTED: The SynthDef and DSP structure were
// drafted with ChatGPT. USER-TESTED / USER-DIRECTED: I
// listened to the depth response and requested adjustments so the
// drone became quieter and darker more gradually during descent.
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
// AI-GENERATED: The event synth, envelope, filtering, panning and
// reverb structure were drafted with ChatGPT as a procedural layer.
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
// AI-GENERATED: The FM synthesis implementation was drafted with
// ChatGPT. USER-DIRECTED: This layer was retained to make deeper
// regions feel less static and more biologically active.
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
// AI-GENERATED / AI-ASSISTED: ChatGPT drafted the noise-based
// ambience, slow modulation, stereo movement and reverb structure.
// USER-TESTED / USER-DIRECTED: I listened to the result,
// judged that it completed the soundscape, and chose this layer
// instead of continuing to add more features.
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
// AI-ASSISTED: Synth creation and synchronisation were developed
// with ChatGPT and tested as part of the working application.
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
    // AI-GENERATED / AI-ASSISTED: ChatGPT helped implement one shared
// depth function so the audio, GUI and LED use the same value.
// USER-DESIGNED / USER-TESTED: The four named depth zones and their
// thresholds express my intended interaction.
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
        // AI-ASSISTED: Serial commands for the LED were developed with
// ChatGPT. USER-IMPLEMENTED / USER-TESTED: I wired the
// RGB LED and resistors, identified and tested its common leg,
// and verified the four colour/zone states on the physical circuit.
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
        // AI-GENERATED: GUI update logic was drafted with ChatGPT to mirror
// the shared depth value and display the current zone.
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
    // AI-GENERATED: The window, labels and slider code were drafted
// with ChatGPT. USER-TESTED: I used the GUI while testing
// the physical dial and the sound response.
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
    // AI-GENERATED / AI-ASSISTED: The event scheduling and probability
// logic were drafted with ChatGPT. USER-DIRECTED: I
// evaluated the resulting activity and kept the existing layers
// rather than adding further wildlife events.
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
    // AI-ASSISTED: ChatGPT helped troubleshoot serial communication and
// the exclusive COM-port access issue. USER-IMPLEMENTED: I
// connected the physical Arduino and confirmed the correct port.
// 13. CONNECT TO ARDUINO
    // --------------------------------------------------------

    // Arduino uses COM12 at 9600 baud.
    // Arduino IDE and Serial Monitor must be closed.

    ~arduino = SerialPort.new(
        "COM12",
        9600
    );


    // --------------------------------------------------------
    // AI-GENERATED / AI-ASSISTED: The serial-reading routine and
// conversion from Arduino readings (0-1023) to depth (0.0-1.0)
// were developed with ChatGPT and tested through the hardware.
// USER-IMPLEMENTED / USER-TESTED: I physically turned the
// potentiometer and checked that it controlled the sound and LED.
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