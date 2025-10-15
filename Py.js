// CaptureScreen.jsx

import React, { useState, useRef, useEffect } from "react";
import { View, TouchableOpacity, Text, StyleSheet } from "react-native";
import { Camera, useCameraDevices } from "react-native-vision-camera";
// Assume overlay component to show guides / pose landmarks

const CaptureScreen = ({ onCapture }) => {
  const [hasPermission, setHasPermission] = useState(false);
  const [isRecording, setIsRecording] = useState(false);
  const cameraRef = useRef(null);
  const devices = useCameraDevices();
  const device = devices.back;

  useEffect(() => {
    (async () => {
      const status = await Camera.requestCameraPermission();
      setHasPermission(status === "authorized");
    })();
  }, []);

  const handleRecord = async () => {
    if (!cameraRef.current) return;
    if (!isRecording) {
      setIsRecording(true);
      const video = await cameraRef.current.startRecording({
        onRecordingFinished: (videoFile) => {
          setIsRecording(false);
          onCapture(videoFile.path);
        },
        onRecordingError: (err) => {
          console.error("Recording error:", err);
          setIsRecording(false);
        },
      });
    } else {
      await cameraRef.current.stopRecording();
      setIsRecording(false);
    }
  };

  if (device == null) return <Text>Loading camera...</Text>;
  if (!hasPermission) return <Text>No camera permission</Text>;

  return (
    <View style={styles.container}>
      <Camera
        ref={cameraRef}
        style={StyleSheet.absoluteFill}
        device={device}
        isActive={true}
        video={true}
        audio={true}
      />
      {/* Overlay: guides */}
      <View style={styles.overlay}>
        {/* e.g. transparent rectangle, markers */}
      </View>
      {/* Controls */}
      <View style={styles.controls}>
        <TouchableOpacity onPress={handleRecord} style={styles.recordButton}>
          <Text style={styles.recordText}>
            {isRecording ? "Stop" : "Record"}
          </Text>
        </TouchableOpacity>
      </View>
    </View>
  );
};

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: "#000" },
  overlay: {
    position: "absolute",
    top: 0, bottom: 0, left: 0, right: 0,
    // e.g. draw guides here
  },
  controls: {
    position: "absolute",
    bottom: 40,
    width: "100%",
    alignItems: "center",
  },
  recordButton: {
    width: 80,
    height: 80,
    borderRadius: 40,
    backgroundColor: "red",
    alignItems: "center",
    justifyContent: "center",
  },
  recordText: { color: "#fff", fontSize: 18 },
});

export default CaptureScreen;
