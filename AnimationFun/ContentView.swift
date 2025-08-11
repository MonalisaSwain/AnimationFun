//
//  ContentView.swift
//  AnimationFun
//
//  Created by Monalisa Swain on 11/08/25.
//

import SwiftUI

struct ContentView: View {
    
    @State var isOn1: Bool = false
    @State var isOn2: Bool = false
    @State var isOn3: Bool = false
    
    
    struct Value {
        var opacity : Double
        var trim: Double
    }
    
    struct ParticleModifier : ViewModifier {
        @State var startTime = Date.now
        @State var particles: [Particle] = []
        
        struct Particle: Codable {
            var amplitude: CGFloat = .random(in: -50...50)
            var delay: TimeInterval = .random(in: 0...2)
        }
        
        func body(content: Content) -> some View {
            content
                .background {
                    TimelineView(.animation) { timelineCtx in
                        let elapsedTime = timelineCtx.date.timeIntervalSince(startTime)
                        Canvas { ctx, size in
                            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .foreground)
                            let heart = ctx.resolveSymbol(id: "particle")!
                            ctx.translateBy(x: size.width/2, y: size.height/2)
                            for p in particles {
                                let time = elapsedTime-p.delay
                                guard time > 0 else { continue }
                                let x = sin(time * .pi) * p.amplitude
                                let y = time * -30
                                ctx.opacity = 1 - time/4
                                ctx.draw(heart, at: .init(x: x, y: y))
                            }
                            
                        } symbols: {
                            content.tag("particle")
                        }
                    }
                    .frame(width: 250, height: 250)
                }
                .onTapGesture {
                    startTime = .now
                    particles = (0..<5).map { _ in Particle()}
                }
        }
    }
    
    var body: some View {
        //1
        VStack {
            ZStack {
                Circle()
                    .stroke(.tertiary, lineWidth: 5)
                
                
                Circle()
                    .trim(from: 0.0, to: isOn1 ? 1 : 0.0)
                    .stroke(.red, lineWidth: 5)
                
                
            }
            .contentShape(Circle()) //to make circle tapable
            .animation(.easeInOut.speed(0.5), value: isOn1)
            .onTapGesture {
                isOn1.toggle()
            }
            .frame(width: 150, height: 150)
            .padding()
            
            //2
            PhaseAnimator([false, true], trigger: isOn2) { active in
                Circle()
                    .fill(isOn2 ? .red : .gray)
                    .scaleEffect(active ? 2 : 1)
            }
            .frame(width: 100, height: 100)
            .animation(.default, value: isOn2)
            .onTapGesture {
                isOn2.toggle()
            }
            .frame(width: 150, height: 150)
            .padding()
            
            //3
            
            let off = Value(opacity: 0.1, trim: 0)
            let on = Value(opacity: 1, trim: 1)
            KeyframeAnimator(initialValue: isOn3 ? on : off, trigger: isOn3) {value in
                ZStack {
                    Circle()
                        .fill(.red.opacity(value.opacity))
                    
                    
                    Circle()
                        .trim(from: 0, to: value.trim)
                        .stroke(.red, lineWidth: 3)
                    
                    
                }
            } keyframes: { _ in
                KeyframeTrack(\.opacity) {
                    if isOn3 {
                        MoveKeyframe(0.1)
                        CubicKeyframe(0.1, duration: 1.5)
                        CubicKeyframe(1, duration: 1)
                    } else {
                        MoveKeyframe(1)
                        CubicKeyframe(0.1, duration: 2)
                    }
                }
                
                KeyframeTrack(\.trim) {
                    if isOn3 {
                        MoveKeyframe(0)
                        CubicKeyframe(1, duration: 2)
                    } else {
                        MoveKeyframe(1)
                        CubicKeyframe(0, duration: 2)
                    }
                    
                }
            }
            .onTapGesture {
                isOn3.toggle()
            }
            .frame(width: 150, height: 150)
            .padding()
            
            //4
            Image(systemName: "heart")
                .symbolVariant(.fill)
                .foregroundStyle(.red)
                .font(.system(size: 80))
                .modifier(ParticleModifier())
                .padding(70)
        }
    }
    
    
}

#Preview {
    ContentView()
}
