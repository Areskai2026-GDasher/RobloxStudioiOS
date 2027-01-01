import SwiftUI

struct ContentView: View {
    @StateObject private var editor = EditorViewModel()

    @AppStorage("sios.welcomeComplete")
    private var welcomeComplete = false

    @AppStorage("sios.setupComplete")
    private var setupComplete = false

    @AppStorage("sios.username")
    private var username = ""

    @State private var accountInput = ""
    @State private var showAccountSettings = false

    var body: some View {
        Group {
            if !welcomeComplete {
                WelcomeScreen {
                    welcomeComplete = true
                }
            } else if !setupComplete {
                AccountSetupScreen(
                    username: $accountInput
                ) {
                    username = accountInput
                    setupComplete = true
                }
            } else {
                StudioHomeView(
                    editor: editor,
                    username: username,
                    onAccountSettings: {
                        showAccountSettings = true
                    }
                )
                .sheet(isPresented: $showAccountSettings) {
                    AccountSettingsView(
                        username: $username,
                        setupComplete: $setupComplete,
                        welcomeComplete: $welcomeComplete
                    )
                }
            }
        }
    }
}

struct WelcomeScreen: View {
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            StudioBackground()

            VStack(spacing: 25) {
                Spacer()

                Image(systemName: "cube.transparent")
                    .font(.system(size: 85))
                    .foregroundStyle(.cyan)

                Text("Hi, Welcome To")
                    .font(.title2)
                    .foregroundStyle(.secondary)

                Text("Roblox SiOS")
                    .font(.system(size: 38, weight: .bold))

                Text("Create. Build. Play.")
                    .foregroundStyle(.secondary)

                Spacer()

                PrimaryButton(title: "Continue", action: onContinue)
            }
            .padding(28)
        }
    }
}

struct AccountSetupScreen: View {
    @Binding var username: String
    let onContinue: () -> Void

    @State private var showNotice = false

    var body: some View {
        ZStack {
            StudioBackground()

            VStack(alignment: .leading, spacing: 22) {
                Spacer()

                Image(systemName: "person.crop.circle")
                    .font(.system(size: 55))
                    .foregroundStyle(.cyan)

                Text("Login To Roblox")
                    .font(.largeTitle.bold())

                Text("Login To Your Roblox Account To Start!")
                    .foregroundStyle(.secondary)

                TextField("Roblox username", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding()
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 14))

                Button {
                    showNotice = true
                } label: {
                    Label("Continue with Roblox", systemImage: "lock.shield")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.cyan)
                        .foregroundStyle(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                Text("Roblox authentication has not yet been integrated. Never enter your Roblox password into this prototype.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Spacer()
            }
            .padding(26)
        }
        .alert("Roblox login not connected", isPresented: $showNotice) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("The secure Roblox authorization integration must be added before account login can be completed.")
        }
    }
}

struct StudioHomeView: View {
    @ObservedObject var editor: EditorViewModel
    let username: String
    let onAccountSettings: () -> Void

    @State private var showingNewProject = false
    @State private var projectName = ""

    var body: some View {
        NavigationStack {
            ZStack {
                StudioBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("ROBLOX SiOS")
                                .font(.caption.bold())
                                .tracking(3)
                                .foregroundStyle(.cyan)

                            Text("What will you create?")
                                .font(.largeTitle.bold())

                            Text("Welcome, \(username)")
                                .foregroundStyle(.secondary)
                        }

                        Button {
                            projectName = ""
                            showingNewProject = true
                        } label: {
                            HStack(spacing: 16) {
                                Image(systemName: "plus")
                                    .font(.title)
                                    .frame(width: 55, height: 55)
                                    .background(.cyan.opacity(0.15))
                                    .clipShape(RoundedRectangle(cornerRadius: 15))

                                VStack(alignment: .leading) {
                                    Text("New Project")
                                        .font(.headline)

                                    Text("Create a new experience")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                            }
                            .padding()
                            .background(.white.opacity(0.06))
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                        }
                        .buttonStyle(.plain)

                        Text("Recent Projects")
                            .font(.title2.bold())

                        if editor.projects.isEmpty {
                            ContentUnavailableView(
                                "No Projects Yet",
                                systemImage: "folder",
                                description: Text("Create your first project to get started.")
                            )
                        } else {
                            ForEach(editor.projects) { project in
                                Button {
                                    editor.openProject(project)
                                } label: {
                                    HStack {
                                        Image(systemName: "cube.transparent")
                                            .foregroundStyle(.cyan)

                                        VStack(alignment: .leading) {
                                            Text(project.name)
                                                .font(.headline)

                                            Text("Roblox SiOS Project")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }

                                        Spacer()

                                        Image(systemName: "chevron.right")
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding()
                                    .background(.white.opacity(0.06))
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(22)
                }
            }
            .navigationTitle("Studio Home")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onAccountSettings) {
                        Image(systemName: "person.crop.circle")
                    }
                }
            }
            .sheet(isPresented: $showingNewProject) {
                NavigationStack {
                    Form {
                        Section("Project Details") {
                            TextField("Project name", text: $projectName)
                        }

                        Section {
                            Button("Create Project") {
                                editor.createProject(name: projectName)
                                showingNewProject = false
                            }
                            .disabled(projectName.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                    }
                    .navigationTitle("New Project")
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Cancel") {
                                showingNewProject = false
                            }
                        }
                    }
                }
            }
            .fullScreenCover(isPresented: $editor.isEditing) {
                StudioEditorScreen(editor: editor)
            }
        }
    }
}

struct AccountSettingsView: View {
    @Binding var username: String
    @Binding var setupComplete: Bool
    @Binding var welcomeComplete: Bool

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Account") {
                    LabeledContent("Username", value: username)

                    Button("Log Out", role: .destructive) {
                        setupComplete = false
                        username = ""
                        dismiss()
                    }
                }

                Section("About") {
                    LabeledContent("App", value: "Roblox SiOS")
                    LabeledContent("Version", value: "1.0")
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct PrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer()
                Image(systemName: "arrow.right")
            }
            .font(.headline)
            .foregroundStyle(.black)
            .padding(18)
            .background(.cyan)
            .clipShape(RoundedRectangle(cornerRadius: 15))
        }
    }
}

struct StudioBackground: View {
    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.045, blue: 0.075)

            RadialGradient(
                colors: [.cyan.opacity(0.15), .clear],
                center: .topLeading,
                startRadius: 10,
                endRadius: 450
            )
        }
        .ignoresSafeArea()
    }
}
