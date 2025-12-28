import SwiftUI
import Speech
import AVFoundation
import SwiftData

// Enum and Struct must be defined OUTSIDE the View
enum WizardStep {
    case idle, askingName, askingDosage, askingInstructions, confirming
}

struct ExtractedMedication: Codable {
    var name: String?
    var dosage: String?
    var frequency: String?
    
    var isComplete: Bool {
        name != nil && !name!.isEmpty && dosage != nil && !dosage!.isEmpty
    }
}

struct VoiceWizardView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var speechManager = SpeechManager()
    @State private var synthesizer = AVSpeechSynthesizer()
    
    @State private var extractedData = ExtractedMedication()
    @State private var assistantMessage = "Ready to add medication. Just tell me what you take."
    @State private var currentStep: WizardStep = .idle

    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Spacer()
                
                // 1. Assistant Status
                VStack(spacing: 15) {
                    ZStack {
                        Circle()
                            .stroke(currentStep == .idle ? Color.gray.opacity(0.2) : Color.blue.opacity(0.3), lineWidth: 4)
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "waveform")
                            .font(.system(size: 30))
                            .foregroundStyle(currentStep == .idle ? .gray : .blue)
                            .symbolEffect(.pulse, isActive: speechManager.isRecording)
                    }
                    
                    Text(assistantMessage)
                        .font(.title3).bold()
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                // 2. Transcription and JSON Display
                if currentStep != .idle {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(speechManager.transcription.isEmpty ? "Listening..." : speechManager.transcription)
                            .font(.body).italic().foregroundStyle(.secondary)
                        
                        if extractedData.name != nil || extractedData.dosage != nil {
                            Divider()
                            HStack {
                                Label(extractedData.name ?? "Finding name...", systemImage: "pills.fill")
                                Spacer()
                                Label(extractedData.dosage ?? "Finding dose...", systemImage: "gauge.with.dots.needle.bottom.50percent")
                            }
                            .font(.caption).bold().foregroundStyle(.blue)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(uiColor: .secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                    .padding(.horizontal, 30)
                }
                
                Spacer()
                
                // 3. Action Controls
                VStack(spacing: 16) {
                    if extractedData.isComplete {
                        Button {
                            saveNewMedication()
                        } label: {
                            Text("Confirm & Save \(extractedData.name!)")
                                .font(.headline).foregroundStyle(.white)
                                .frame(maxWidth: .infinity).frame(height: 56)
                                .background(Color.green).clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .padding(.horizontal, 40)
                    }

                    Button {
                        if currentStep == .idle {
                            startWizard()
                        } else {
                            // This now forces the current transcription into the logic
                            handleUserResponse(speechManager.transcription)
                        }
                    } label: {
                        HStack {
                            Image(systemName: currentStep == .idle ? "mic.fill" : "arrow.right.circle.fill")
                            Text(currentStep == .idle ? "Start Voice Intake" : "Process Details")
                        }
                        .font(.headline).foregroundStyle(.white)
                        .frame(maxWidth: .infinity).frame(height: 56)
                        .background(currentStep == .idle ? Color.blue : Color.red)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal, 40)
                    
                    if currentStep != .idle {
                        Button("Cancel") { resetWizard() }
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.bottom, 40)
            }
            .navigationTitle("Voice Assistant")
        }
    }
    
    // MARK: - AI Extraction Logic
    
    func handleUserResponse(_ text: String) {
        let input = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let lowerInput = input.lowercased()
        
        // Safety First
        if lowerInput.contains("double") || lowerInput.contains("extra") {
            assistantMessage = "I heard 'double dose'. Please confirm if this is correct. I cannot give medical advice."
            speak(assistantMessage)
            return
        }

        // 1. Extraction Hunt
        let stopWords = ["i", "take", "am", "taking", "a", "the", "my", "it", "is"]
        let words = input.components(separatedBy: .whitespaces)
        
        // Find Name
        if extractedData.name == nil {
            if let found = words.first(where: { !stopWords.contains($0.lowercased()) && Double($0) == nil }) {
                extractedData.name = found.capitalized.trimmingCharacters(in: .punctuationCharacters)
            }
        }
        
        // Find Dosage (Look for mg, ml, etc)
        if extractedData.dosage == nil {
            let pattern = #"\d+\s?(mg|ml|mcg|pill|tablet|gram)"#
            if let range = lowerInput.range(of: pattern, options: .regularExpression) {
                extractedData.dosage = String(input[range])
            }
        }

        // 2. Logic Branching
        if extractedData.isComplete {
            assistantMessage = "Got it: \(extractedData.name!) \(extractedData.dosage!). Tap Confirm to save."
            speak(assistantMessage)
            speechManager.stopRecording()
        } else if extractedData.name != nil {
            assistantMessage = "Found \(extractedData.name!). Now, what is the dosage (e.g. 20mg)?"
            speak(assistantMessage) { listen() }
        } else {
            assistantMessage = "I didn't catch the name clearly. Could you say it again?"
            speak(assistantMessage) { listen() }
        }
    }

    func startWizard() {
        currentStep = .askingName
        assistantMessage = "What is the medication name and dosage?"
        speak(assistantMessage) { listen() }
    }

    func saveNewMedication() {
        let newMed = Medication(name: extractedData.name ?? "", dosage: extractedData.dosage ?? "", isActive: true)
        modelContext.insert(newMed)
        resetWizard()
    }

    func speak(_ text: String, completion: (() -> Void)? = nil) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        synthesizer.speak(utterance)
        if let completion = completion {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { completion() }
        }
    }

    func listen() { speechManager.startRecording { _ in } }

    func resetWizard() {
        speechManager.stopRecording()
        currentStep = .idle
        extractedData = ExtractedMedication()
        assistantMessage = "Ready to add medication. Just tell me what you take."
    }
}
