//
//  Sheets.swift
//  Ember
//
//  Bottom sheets for placing pins and viewing friend notes.
//

import SwiftUI
import CoreLocation

struct PlacePinSheet: View {
    let selectedEmoji: String
    @Binding var visibility: Visibility
    @Binding var note: String
    var onConfirm: () -> Void
    var onCancel: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Drag handle
            Capsule()
                .fill(Color.primary.opacity(0.2))
                .frame(width: 36, height: 4)
                .padding(.top, 10)
                .padding(.bottom, 14)

            // Emoji header
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.orange.opacity(0.22), Color.pink.opacity(0.14)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 54, height: 54)
                    Text(selectedEmoji)
                        .font(.system(size: 30))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Drop your vibe")
                        .font(.headline)
                    Text("Who can see this?")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(.horizontal, 20)

            VStack(spacing: 10) {
                Picker("Visibility", selection: $visibility) {
                    ForEach(Visibility.allCases) { v in
                        Text(v.label).tag(v)
                    }
                }
                .pickerStyle(.segmented)

                TextField("Add a note (optional)", text: $note)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: note) {
                        if note.count > 80 {
                            note = String(note.prefix(80))
                        }
                    }

                HStack(spacing: 12) {
                    Button("Cancel", role: .cancel) { onCancel() }
                        .frame(maxWidth: .infinity)
                        .buttonStyle(.bordered)

                    Button(action: onConfirm) {
                        Label("Drop it", systemImage: "mappin.and.ellipse")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.orange)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 8)
        }
    }
}

struct FriendNoteSheet: View {
    let pin: EmojiPin
    let userLocation: CLLocation?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Text(pin.emoji).font(.largeTitle)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Friend's Pin").font(.headline)
                    if let d = distanceText { Text(d).foregroundStyle(.secondary).font(.subheadline) }
                }
                Spacer()
            }
            Divider()
            if let note = pin.note, !note.isEmpty {
                Text(note)
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("No note provided").foregroundStyle(.secondary)
            }
        }
        .padding()
    }

    private var distanceText: String? {
        guard let user = userLocation else { return nil }
        let dist = user.distance(from: CLLocation(latitude: pin.latitude, longitude: pin.longitude))
        if dist >= 1000 {
            return String(format: "%.1f km away", dist / 1000)
        } else {
            return String(format: "%.0f m away", dist)
        }
    }
}
