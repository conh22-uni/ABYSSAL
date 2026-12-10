# ABYSSAL
### An interactive procedural underwater soundscape

**Author:** Conor Harris UP2096807
**Module:** Sound and Music Programming 
**Platform:** SuperCollider and Arduino Uno R3  
**Date:** December 2026

---

## 1. About the Project

ABYSSAL is an interactive soundscape inspired by the ocean and the changes in atmosphere as you descend further underwater.

The idea started with a fairly simple concept: use a physical dial to represent ocean depth, with the sound changing as the dial is turned. I wanted the user to feel as though they were gradually moving away from the surface and into a darker, quieter environment.

The dial is connected to an Arduino Uno, which sends its readings to SuperCollider. SuperCollider uses this information to control several layers of procedurally generated audio. An RGB LED also changes colour depending on the current depth, while a graphical interface displays the depth percentage and current zone.

The experience is divided into four zones: Surface, Twilight, Midnight and Abyss. Each one has its own character, with changes to filtering, volume and the behaviour of the generated sounds.

Rather than creating a fixed piece of music, I wanted to build something that responds to the user and develops differently depending on how they interact with it.

## 2. Project Aims

I started with three main aims:

1. Create an evolving underwater soundscape using computational sound and procedural audio.
2. Use an Arduino-based physical control to change the soundscape in real time.
3. Explore how sound can communicate the idea of depth through filtering, volume, modulation and spatial effects.

These aims helped guide the decisions I made during development and provide the basis for the evaluation later in this README. They should be checked against the exact wording of the original project proposal before submission.

## 3. Who Is It For?

I see ABYSSAL as something aimed at people interested in interactive sound art, experimental music and audiovisual experiences. It isn't really designed around traditional music listening. Instead, the idea is to give someone an environment they can explore through sound.

Using a Jobs to Be Done approach, I wanted the user to be able to:

- Explore an environment through sound without needing to understand how synthesis works.
- Physically influence what they hear using a simple dial.
- Recognise changes in depth through both audio and visual feedback.
- Discover different sounds and variations rather than listening to the same sequence every time.

The physical dial is an important part of this. I wanted the interaction to feel straightforward and intuitive, so someone could pick it up and begin exploring without needing a lengthy explanation.

## 4. Influences and Tools

### SuperCollider

SuperCollider was chosen because it allows sound to be generated and manipulated through code in real time. I wanted the soundscape to be built from individual layers that could respond to the depth control independently, rather than relying on pre-recorded audio.

Its synthesis definitions and unit generators made it possible to build the different sound sources and effects while keeping them organised within one application.

### Arduino and Physical Interaction

I chose an Arduino Uno because it offered a relatively simple way to connect a physical control to the software. The potentiometer provides a continuous input, while the RGB LED gives the user immediate feedback about their current position.

I was also interested in the idea of physical interfaces becoming musical instruments. Work presented at the New Interfaces for Musical Expression (NIME) conference explores how physical objects and gestures can be used to create interactive musical and visual experiences.

One example is *Sound Rose* by Crevoisier et al. (2006), which uses a touch-sensitive table as an interactive instrument. ABYSSAL takes a smaller-scale approach to a similar idea, using a familiar dial as the main way of interacting with the sound.

### Underwater Soundscape Research

Research into real underwater soundscapes helped inform the overall direction of the project. Basan et al. (2024), for example, investigate underwater ambient noise in the North Sea and examine the contribution of different environmental and human-made sources.

This helped reinforce the idea that an underwater environment shouldn't consist of just one continuous sound. There are background textures as well as more identifiable acoustic events.

I used this as inspiration when developing the combination of continuous drone, ambient noise and randomly generated tonal sounds. The result is an artistic interpretation of an underwater environment rather than an attempt to recreate a real ocean recording.

## 5. What You Need to Run It

### Hardware

- Arduino Uno R3
- 10k potentiometer
- Common-cathode RGB LED
- Three 220 Ω resistors
- Breadboard and jumper wires
- USB cable

### Software

- SuperCollider
- Arduino IDE
- Arduino Uno board support

The project was developed on Windows using a Samsung Galaxy Book laptop. Audio was tested using the laptop's built-in speakers.

### Wiring

**Potentiometer**

| Connection | Arduino |
|---|---|
| Outer leg 1 | 5V |
| Middle leg | A0 |
| Outer leg 2 | GND |

**RGB LED**

| Connection | Arduino |
|---|---|
| Red | D9, through 220 Ω resistor |
| Green | D10, through 220 Ω resistor |
| Blue | D11, through 220 Ω resistor |
| Common cathode | GND |

The two outer potentiometer legs can be swapped. This simply reverses the direction in which the depth value increases.

## 6. How to Use ABYSSAL

1. Connect the Arduino Uno to the computer using USB.
2. Open the Arduino sketch in the Arduino IDE.
3. Select the correct board and serial port, then upload the sketch.
4. Close the Arduino IDE completely before running SuperCollider. This is important because the IDE can keep hold of the serial port.
5. Open the main ABYSSAL SuperCollider file.
6. Check that the serial port in the code matches the Arduino's assigned port. During development, this was `COM12`.
7. Evaluate the complete SuperCollider code block.
8. Once the audio server and serial connection are running, the soundscape and graphical interface should become active.
9. Turn the potentiometer to explore the different depth zones.

The Arduino sends its potentiometer readings to SuperCollider at 9600 baud. If the Arduino uses a different COM port on another computer, the port setting in the SuperCollider code will need to be changed.

To stop the application, use `Ctrl + .` in SuperCollider. Close the depth-control window if it remains open.

## 7. How the Depth Control Works

The potentiometer produces a reading between 0 and 1023. SuperCollider converts this into a value between 0.0 and 1.0, which is used throughout the application as the main depth parameter.

I decided to use four zones to give the experience a clearer sense of progression:

| Depth | Zone | What happens |
|---|---|---|
| 0.00–0.24 | Surface | Brighter sound and more prominent drone |
| 0.25–0.49 | Twilight | Sound begins to darken and become more subdued |
| 0.50–0.74 | Midnight | Further filtering and reduced drone volume |
| 0.75–1.00 | Abyss | Darkest sound, with the ambient layer becoming more prominent |

The RGB LED changes colour as the user moves between these zones. The graphical interface also updates to show the current percentage and zone name.

One of the main decisions here was to make the depth value control several things at once. This means that turning the dial changes the overall character of the environment, rather than simply making one sound louder or quieter.

## 8. How It Was Built

I started by getting a basic sound running in SuperCollider. The first version was a continuous drone made from sine-wave oscillators. I then introduced a depth parameter that controlled its volume and low-pass filter cutoff.

During testing, I noticed that the drone wasn't becoming quieter until the depth value was quite high. I adjusted the mapping so that the change was more noticeable throughout the dial's range.

Once the basic sound was working, I started adding more layers.

Short randomly generated sounds were introduced to give the environment some activity. I then added frequency modulation to create more complex tones. After listening to these layers together, I felt the soundscape needed something more continuous in the background. This led to the addition of the ambient current layer, which uses pink noise and brown noise alongside filtering, modulation, panning and reverb.

### Getting the Arduino Working

I tested the hardware separately before connecting everything together. The potentiometer was checked to make sure it produced changing readings, and I tested the RGB LED's individual colour channels before implementing the four zones.

The next challenge was getting the Arduino and SuperCollider to communicate. The Arduino sends its readings over serial, which SuperCollider reads and converts into the shared depth value.

I initially encountered an access error when trying to open the Arduino's COM port. The problem was that the Arduino IDE was still using the port. Closing the IDE completely allowed SuperCollider to access it.

Once the incoming data was working, I connected the depth value to the audio and graphical interface. I then added communication in the opposite direction, allowing SuperCollider to send zone commands back to the Arduino so that the RGB LED would change colour.

This was one of the more important parts of the project because it brought the physical and software elements together into one working system.

### How the Software Is Structured

ABYSSAL uses SuperCollider's server-based synthesis architecture. Individual sound sources are defined using separate `SynthDef` objects, keeping the different layers independent while allowing them to respond to the same depth parameter.

The Arduino does not generate or process the audio itself. Its role is to provide physical input through the potentiometer and display depth-zone feedback through the RGB LED. SuperCollider receives this input, manages the sound generation and sends the appropriate LED command back to the Arduino.

The main application consists of four synthesis layers:

- `\abyssDrone`: the continuous foundation of the soundscape, using slightly detuned sine oscillators.
- `\deepCall`: short tonal events with randomly selected frequencies and stereo positions.
- `\abyssFM`: frequency-modulated tones that introduce additional timbral variation.
- `\abyssCurrent`: a continuous noise-based layer using pink noise and brown noise, filtering, slow modulation, stereo movement and reverberation.

A running `Routine` schedules the generated sound events. Its timing and the probability of certain events change with depth. The continuous layers remain active and respond to the shared depth value.

### Main Technical Decisions

A few decisions shaped the final implementation:

- **One shared depth value:** This keeps the audio, GUI and LED synchronised.
- **Separate synthesis definitions:** Each sound layer can be developed and controlled independently.
- **Smoothed parameter changes:** Lag-based smoothing helps prevent sudden jumps when the dial moves.
- **Randomised sound events:** Random frequency, timing and stereo positioning make the soundscape less repetitive.
- **Four depth zones:** These provide a simple structure for the user's journey through the environment.

## 9. Testing and Evaluation

I tested the project in stages, starting with the individual components and gradually bringing them together.

Testing included:

- Checking that the Arduino potentiometer produced changing analogue readings.
- Testing the RGB LED colour channels independently.
- Confirming serial communication between Arduino and SuperCollider.
- Checking that the SuperCollider interface responded to incoming depth values.
- Confirming that the physical potentiometer controlled the audio.
- Testing all four depth zones and their corresponding LED colours.
- Listening at different depth values to assess filtering, volume changes, event behaviour and the ambient layer.
- Testing movement in both directions and checking for interruptions or instability.

### Aim 1: Create an evolving underwater soundscape

I believe this aim was achieved. The final soundscape combines a continuous drone, short generated sound events, frequency-modulated tones and a noise-based ambient layer.

The different layers help create a more complete environment than the original drone alone. In particular, the ambient current gives the soundscape a continuous background texture, while the other sounds provide variation.

This also connects with research into underwater soundscapes by Basan et al. (2024), which highlights the range of sources that contribute to underwater ambient noise.

However, I wouldn't describe ABYSSAL as a realistic simulation of the ocean. The sounds are synthesised rather than taken from actual marine recordings, and the filtering is used as a creative way of communicating depth rather than accurately modelling underwater acoustics.

### Aim 2: Create a physical control system

This aim was achieved through the Arduino and SuperCollider integration.

The potentiometer provides a straightforward way to control the soundscape, and the RGB LED gives physical feedback as the user moves between depth zones. The graphical interface provides another way of seeing the current depth.

Getting the two systems to communicate in both directions was particularly important. The Arduino sends the depth reading to SuperCollider, while SuperCollider sends the current zone back to the Arduino.

The finished system demonstrates how a relatively simple piece of hardware can become an interactive controller for a more complex software application.

### Aim 3: Explore how sound can communicate depth

This aim was achieved by mapping the depth parameter to several synthesis and processing techniques.

As the user descends, the low-pass filter removes more of the higher frequencies and the main drone becomes quieter. The ambient layer becomes more prominent, helping the overall sound change without simply fading away.

I think this creates a recognisable progression between the four zones. However, the relationship is ultimately subjective. The sound is intended to suggest depth to the listener, rather than represent exact underwater acoustic conditions.

### Overall Reflection

One of the strongest parts of ABYSSAL is how the different components work together. The physical dial, audio engine, graphical interface and LED all respond to the same depth value, which gives the project a clear central idea.

The project also developed considerably from its initial version. What began as a drone controlled by a potentiometer became a multi-layered procedural soundscape with two-way hardware communication.

There are still limitations. The soundscape is an interpretation rather than a scientific simulation, and the single potentiometer means that users cannot control individual sound layers separately. The built-in laptop speakers also limit how well very low frequencies can be heard.

If I were to continue developing the project, I would be interested in experimenting with recorded underwater audio, more advanced spatialisation and additional environmental sounds. I chose not to expand the number of sound sources further in this version because I wanted to keep the interaction and overall design manageable.

## 10. AI Collaboration

AI tools were used throughout development as a way of exploring ideas, working through technical problems and developing the SuperCollider and Arduino implementation.

This included assistance with synthesis techniques, serial communication, debugging and organising the code. However, suggestions were not simply accepted without testing. They were evaluated by running them in SuperCollider and checking their behaviour with the actual Arduino hardware.

Some suggestions required modification or further debugging before they worked as intended. The serial communication and depth-control integration were particularly iterative parts of the process.

AI-generated contributions are acknowledged in the relevant source-code comments. The accompanying AI collaboration logbook provides a more detailed record of selected interactions, prompts, outputs and decisions.

## 11. References

Arduino. (n.d.). *Arduino Uno Rev3*. https://store.arduino.cc/products/arduino-uno-rev3

Basan, F., Fischer, J.-G., Putland, R., Brinkkemper, J., de Jong, C. A. F., Binnerts, B., Norro, A., Kühnel, D., Ødegaard, L.-A., Andersson, M., Lalander, E., Tougaard, J., Griffiths, E. T., Kosecka, M., Edwards, E., Merchant, N. D., de Jong, K., Robinson, S., Wang, L., & Kinneging, N. (2024). The underwater soundscape of the North Sea. *Marine Pollution Bulletin, 198*, Article 115891. https://doi.org/10.1016/j.marpolbul.2023.115891

Crevoisier, A., Bornand, C., Guichard, A., Matsumura, S., & Arakawa, C. (2006). Sound Rose: Creating music and images with a touch table. In *Proceedings of the International Conference on New Interfaces for Musical Expression* (pp. 212–215). https://doi.org/10.5281/zenodo.1176853

SuperCollider. (n.d.). *SuperCollider documentation*. https://doc.sccode.org/

SuperCollider. (n.d.). *FreeVerb2*. https://doc.sccode.org/Classes/FreeVerb2.html

SuperCollider. (n.d.). *LPF*. https://doc.sccode.org/Classes/LPF.html

SuperCollider. (n.d.). *SynthDef*. https://doc.sccode.org/Classes/SynthDef.html

---

## 12. Repository Contents

The final repository should contain:

- `README.md` - Project overview, setup instructions and documentation.
- `ABYSSAL.scd` - Main SuperCollider application.
- `ABYSSAL_Arduino.ino` - Arduino sketch.
- `AI_Logbook.pdf` - AI collaboration logbook.
- A reference or link to the accompanying viva recording.