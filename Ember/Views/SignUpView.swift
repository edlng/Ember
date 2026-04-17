//
//  SignUpView.swift
//  Ember
//
//  Create a new account via /auth/register.
//

import SwiftUI

struct SignUpView: View {
    @EnvironmentObject var auth: AuthStore
    @Environment(\.dismiss) private var dismiss

    @State private var username: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isLoading: Bool = false
    @State private var error: String? = nil

    var body: some View {
        ZStack {
            // Ember gradient matching AuthView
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
                // Compact branding header
                VStack(spacing: 8) {
                    if UIImage(named: "logo") != nil {
                        Image("logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 72, height: 72)
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                    }
                    Text("Create Account")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.12), radius: 4, x: 0, y: 2)
                    Text("Join the vibe.")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white.opacity(0.88))
                }
                .padding(.top, 64)

                Spacer()

                // Sign-up form card
                GlassSurface {
                    VStack(spacing: 16) {
                        VStack(spacing: 10) {
                            TextField("Username", text: $username)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                                .glassInputStyle()

                            TextField("Email", text: $email)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                                .autocorrectionDisabled(true)
                                .glassInputStyle()

                            SecureField("Password", text: $password)
                                .glassInputStyle()
                        }

                        if let error = error {
                            Text(error)
                                .font(.footnote)
                                .foregroundStyle(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        Button(action: submit) {
                            HStack(spacing: 8) {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(.circular)
                                        .tint(.white)
                                }
                                Text("Create Account").bold()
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
                        .disabled(isLoading || username.isEmpty || email.isEmpty || password.isEmpty)
                        .opacity(isLoading || username.isEmpty || email.isEmpty || password.isEmpty ? 0.55 : 1)

                        Button("Already have an account? Sign in") {
                            dismiss()
                        }
                        .buttonStyle(.plain)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 52)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    @MainActor
    private func submit() {
        error = nil
        isLoading = true
        Task { @MainActor in
            defer { isLoading = false }
            do {
                try await AuthAPI.register(username: username, email: email, password: password)
                _ = try await auth.login(email: email, password: password)
            } catch {
                self.error = error.localizedDescription
            }
        }
    }
}
