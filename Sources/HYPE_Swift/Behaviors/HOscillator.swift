import Foundation

/// Goes back and forth between two values.
public final class HOscillator: HValueBehavior {
    public enum Waveform: Sendable {
        case sine
        /// Straight up and down.
        case triangle
        /// Straight up, and then back in one go.
        case saw
        /// Only the highest and lowest values.
        case square
        /// Mostly near the ends, with quick changes in between.
        case ease
    }

    /// The lowest and highest values. They can be the other way around. With three
    /// components, it can move in space or change all sizes.
    public var from: HVector
    public var to: HVector
    /// How many degrees of the wave to advance every frame.
    public var speed: Float
    /// Multiplies the place in the wave.
    public var frequency: Float
    /// The place in the wave, in degrees.
    public var step: Float {
        didSet { if !isRunning { (startStep, runs) = (step, 0) } }
    }
    public var waveform: Waveform
    /// Added to the result.
    public var relativeValue: HVector = .zero
    /// Cuts off the wave outside these values, before ``offset`` and ``relativeValue`` are added.
    public var clipping: ClosedRange<Float>?
    public var offset: Float = 0
    /// Other waves to add to this one. They follow the step of this one, at their own speed.
    public var amplifiers: [HOscillator] = []
    /// Other waves to subtract from this one.
    public var reducers: [HOscillator] = []

    public private(set) var values: HVector = .zero
    /// The place in the wave without the range, from -1 to 1.
    public private(set) var rawValue: Float = 0
    /// Without ``relativeValue``.
    private var mapped: HVector = .zero

    private var startStep: Float
    private var runs = 0
    private var isRunning = false
    private var propertyTarget = HPropertyTarget(property: .y)

    public var target: HDrawable? {
        get { propertyTarget.drawable }
        set { propertyTarget.drawable = newValue }
    }
    public var property: HProperty {
        get { propertyTarget.property }
        set { propertyTarget.property = newValue }
    }

    public init(
        from: HVector, to: HVector, speed: Float = 1, frequency: Float = 1, step: Float = 0, waveform: Waveform = .sine
    ) {
        self.from = from
        self.to = to
        self.speed = speed
        self.frequency = frequency
        self.step = step
        self.waveform = waveform
        startStep = step
    }

    public convenience init(
        from: Float, to: Float, speed: Float = 1, frequency: Float = 1, step: Float = 0, waveform: Waveform = .sine
    ) {
        self.init(
            from: HVector(repeating: from), to: HVector(repeating: to),
            speed: speed, frequency: frequency, step: step, waveform: waveform
        )
    }

    public func copy() -> HOscillator {
        let copy = HOscillator(from: from, to: to, speed: speed, frequency: frequency, step: step, waveform: waveform)
        copy.startStep = startStep
        copy.runs = runs
        copy.relativeValue = relativeValue
        copy.clipping = clipping
        copy.offset = offset
        copy.amplifiers = amplifiers.map { $0.copy() }
        copy.reducers = reducers.map { $0.copy() }
        copy.property = property
        return copy
    }

    public func run() {
        isRunning = true
        defer { isRunning = false }
        rawValue = waveform.value(at: (step * frequency).truncatingRemainder(dividingBy: 360))
        mapped = from + (to - from) * ((rawValue + 1) / 2)
        for other in amplifiers { mapped += valueInStep(of: other) }
        for other in reducers { mapped -= valueInStep(of: other) }
        if let clipping {
            mapped.clamp(
                lowerBound: HVector(repeating: clipping.lowerBound), upperBound: HVector(repeating: clipping.upperBound)
            )
        }
        mapped += offset
        values = mapped + relativeValue
        step += speed
        runs += 1
        propertyTarget.write(values)
    }

    private func valueInStep(of other: HOscillator) -> HVector {
        other.step = startStep + Float(runs) * other.speed
        other.run()
        return other.mapped
    }
}

extension HOscillator.Waveform {
    /// The wave, from -1 to 1, at an angle in degrees.
    func value(at degrees: Float) -> Float {
        let half = degrees.truncatingRemainder(dividingBy: 180)
        let isSecondHalf = degrees.truncatingRemainder(dividingBy: 360)
        switch self {
        case .sine:
            return sin(degrees * .pi / 180)
        case .triangle:
            let up = half / 90 > 1 ? 2 - half / 90 : half / 90
            return isSecondHalf > 180 ? -up : up
        case .saw:
            return half / 180 - (isSecondHalf >= 180 ? 1 : 0)
        case .square:
            return isSecondHalf > 180 ? -1 : 1
        case .ease:
            var t = Self.fraction(degrees) * 2
            if t < 1 { return pow5(t) - 1 }
            t -= 2
            return pow5(t) + 1
        }
    }

    private func pow5(_ x: Float) -> Float { x * x * x * x * x }

    /// From 0 to 1 in the first half of the wave, and back in the second.
    private static func fraction(_ degrees: Float) -> Float {
        let rest = degrees.truncatingRemainder(dividingBy: 360)
        return rest < 180 ? rest / 180 : 2 - rest / 180
    }
}
