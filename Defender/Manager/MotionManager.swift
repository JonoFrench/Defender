//
//  MotionManager.swift
//  Defender
//
//  Created by Jonathan French on 30.11.26.
//


import CoreMotion
import Combine


class MotionManager: ObservableObject {

    var motionManager = CMMotionManager()

    var pitch: Double = 0.0
    var roll:Double = 0.0

    private var neutralRoll: Double = 0.0
    private var neutralPitch: Double = 0.0

    init() {

        motionManager.deviceMotionUpdateInterval = 1.0 / 60.0

        if motionManager.isDeviceMotionAvailable {

            motionManager.startDeviceMotionUpdates(to: .main) {
                [weak self] data, _ in

                guard let self, let data else { return }

                let rawRoll = data.attitude.roll
                let rawPitch = data.attitude.pitch

                let rollDifference = rawRoll - self.neutralRoll
                let pitchDifference = rawPitch - self.neutralPitch

                // Handle angle wrapping
                self.roll = atan2(
                    sin(rollDifference),
                    cos(rollDifference)
                )
                self.pitch = atan2(
                    sin(pitchDifference),
                    cos(pitchDifference)
                )
            }
        }
    }

    func calibrate() {

        guard let data = motionManager.deviceMotion else {
            return
        }
        neutralPitch = data.attitude.pitch
        neutralRoll = data.attitude.roll
        roll = 0
        pitch = 0
    }
}

