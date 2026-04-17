//
//  AuthView.swift
//  Ember
//

import SwiftUI

struct AuthView: View {
    @EnvironmentObject var auth: AuthStore
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var error: String? = nil
    @State private var isLoading: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Ember gradient — warm amber fading to system background
                LinearGradient(
                    colors: [
                        Color.orange,
                        Color.pink.opacity(0.55),
                        Color(.systemBackground)
                    ],
                    startPoint: .top,
                    endPoint: UnitPoint(x: 0.5, y: 0.72)
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Branding header
                    VStack(spacing: 10) {
                        if UIImage(named: "logo") != nil {
                            Image("logo")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 96, height: 96)
                                .shadow(color: .black.opacity(0.22), radius: 14, x: 0, y: 7)
                        }
                        Text("Ember")
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
                        Text("Drop your vibe, anywhere.")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.white.opacity(0.88))
                    }
                    .padding(.top, 72)

                    Spacer()

                    // Sign-in form card
                    GlassSurface {
                        VStack(spacing: 16) {
                            VStack(spacing: 10) {
                                TextField("Email", text: $email)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled(true)
                                    .keyboardType(.emailAddress)
                                    .glassInputStyle()

                                SecureField("Password", text: $password)
                                    .glassInputStyle()
                            }

                            if let error = error {
                                Text(error)
                                    .foregroundStyle(.red)
                                    .font(.footnote)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }

                            Button(action: submit) {
                                HStack(spacing: 8) {
                                    if isLoading {
                                        ProgressView()
                                            .progressViewStyle(.circular)
                                            .tint(.white)
                                    }
                                    Text("Sign In").bold()
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill(LinearGradient(
                                            colors: [Color.orange, Color.pink.opacity(0.9)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ))
                                )
                                .foregroundStyle(.white)
                                .shadow(color: Color.orange.opacity(0.32), radius: 14, x: 0, y: 8)
                            }
                            .buttonStyle(.plain)
                            .disabled(isLoading || email.isEmpty || password.isEmpty)
                            .opacity(isLoading || email.isEmpty || password.isEmpty ? 0.55 : 1)

                            NavigationLink {
                                SignUpView()
                            } label: {
                                Text("Don't have an account? Sign up")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 52)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    @MainActor
    private func submit() {
        error = nil
        isLoading = true
        Task { @MainActor in
            defer { isLoading = false }
            do {
                try await Task.sleep(nanoseconds: 400_000_000)
                let ok = try await auth.login(email: email, password: password)
                if !ok {
                    error = "Invalid credentials"
                }
            } catch let e {
                self.error = e.localizedDescription
            }
        }
    }
}
