# Sign Language Demo - Quick Run

## Overview

This Flutter demo showcases two main functionalities:
-   **Sign → Speech**: Streams video from a Python script, displays it in the app, and uses Text-to-Speech (TTS) to announce the recognized words.
-   **Speech → Sign**: Converts microphone audio to text and displays placeholder sign visuals for each word.

## Files Added/Modified

-   `lib/screens/home.dart`: Main demo home screen with language selection.
-   `lib/screens/camera_mode.dart`: Displays a network MJPEG stream and fetches recognized words for TTS.
-   `lib/screens/speech_mode.dart`: Converts microphone audio to text.
-   `vid.py`: A Python script that uses OpenCV and FastAPI to stream webcam video with timed word overlays.
-   `video_viewer/`: A local Flutter package created to handle the MJPEG stream.

## Setup

### 1. Python Backend Setup

The backend is a Python script that streams your webcam.

**Dependencies:**

First, install the required Python packages. It's recommended to use a virtual environment.

```powershell
# Create and activate a virtual environment
python -m venv .venv
.\.venv\Scripts\Activate.ps1

# Install packages
pip install opencv-python fastapi uvicorn
```

**Running the Video Stream Server:**

Run the `vid.py` script. This will start a server on `0.0.0.0:8001`.

```powershell
python vid.py
```

The server provides two endpoints:
-   `http://<YOUR_IP>:8001/video_feed`: The MJPEG video stream.
-   `http://<YOUR_IP>:8001/current_word`: The currently displayed word.

### 2. Flutter App Setup

**Dependencies:**

Fetch the Flutter packages, including the local `video_viewer` package.

```powershell
flutter pub get
```

**Running the App:**

Run the app on an emulator or a physical device.

```powershell
flutter run
```

**Important:** The app is configured to connect to the Python server at `http://10.0.2.2:8001`.
-   This IP (`10.0.2.2`) is a special alias for your host machine's loopback address (127.0.0.1) from inside the Android emulator.
-   If you are running on a **physical device**, you must change the IP address in `lib/screens/camera_mode.dart` to your computer's local network IP (e.g., `http://192.168.1.5:8001`).
