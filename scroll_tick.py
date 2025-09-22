#!/usr/bin/env python3

from evdev import InputDevice, categorize, ecodes
import subprocess
import threading

# Change these paths to your audio files
scroll_sound = '/home/kshiyo/Downloads/scroll_tick.mp3'
key_sound = '/home/kshiyo/Downloads/keystroke.wav'

# Your mouse event device (scroll)
mouse_device_path = '/dev/input/event1'
# Your keyboard event device
keyboard_device_path = '/dev/input/event0'  # ← update if needed

mouse_dev = InputDevice(mouse_device_path)
kbd_dev = InputDevice(keyboard_device_path)

def play_sound(sound_file):
    subprocess.Popen(['paplay', sound_file])

def listen_mouse():
    print("Listening for scroll events on", mouse_device_path)
    for event in mouse_dev.read_loop():
        if event.type == ecodes.EV_REL and event.code == ecodes.REL_WHEEL:
            play_sound(scroll_sound)

def listen_keyboard():
    print("Listening for key events on", keyboard_device_path)
    for event in kbd_dev.read_loop():
        if event.type == ecodes.EV_KEY and event.value == 1:  # key down
            play_sound(key_sound)

# Run both listeners in separate threads
mouse_thread = threading.Thread(target=listen_mouse)
keyboard_thread = threading.Thread(target=listen_keyboard)

mouse_thread.start()
keyboard_thread.start()

mouse_thread.join()
keyboard_thread.join()
