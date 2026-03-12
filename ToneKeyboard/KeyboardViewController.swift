import UIKit

/// Custom keyboard extension that provides AI-powered tone rewriting.
/// Displays a tone selection bar above a minimal utility keyboard.
/// When a tone is tapped, it captures the current input text,
/// rewrites it via OpenAI, and replaces it in the text field.
class KeyboardViewController: UIInputViewController {

    // MARK: - UI Elements

    private var toneScrollView: UIScrollView!
    private var toneStackView: UIStackView!
    private var statusLabel: UILabel!
    private var nextKeyboardButton: UIButton!
    private var deleteButton: UIButton!
    private var spaceButton: UIButton!
    private var returnButton: UIButton!
    private var bottomBar: UIStackView!

    private let aiEngine = AIRewriteEngine.shared

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
    }

    // MARK: - UI Setup

    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.10, green: 0.10, blue: 0.18, alpha: 1.0)

        // Main container
        let mainStack = UIStackView()
        mainStack.axis = .vertical
        mainStack.spacing = 6
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.topAnchor, constant: 6),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            mainStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -4)
        ])

        // Status label
        statusLabel = UILabel()
        statusLabel.text = "Select a tone to rewrite your message"
        statusLabel.textColor = UIColor.white.withAlphaComponent(0.4)
        statusLabel.font = .systemFont(ofSize: 11)
        statusLabel.textAlignment = .center
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.heightAnchor.constraint(equalToConstant: 18).isActive = true
        mainStack.addArrangedSubview(statusLabel)

        // Tone scroll view
        toneScrollView = UIScrollView()
        toneScrollView.showsHorizontalScrollIndicator = false
        toneScrollView.translatesAutoresizingMaskIntoConstraints = false
        toneScrollView.heightAnchor.constraint(equalToConstant: 44).isActive = true

        toneStackView = UIStackView()
        toneStackView.axis = .horizontal
        toneStackView.spacing = 6
        toneStackView.translatesAutoresizingMaskIntoConstraints = false
        toneScrollView.addSubview(toneStackView)

        NSLayoutConstraint.activate([
            toneStackView.topAnchor.constraint(equalTo: toneScrollView.topAnchor),
            toneStackView.leadingAnchor.constraint(equalTo: toneScrollView.leadingAnchor, constant: 4),
            toneStackView.trailingAnchor.constraint(equalTo: toneScrollView.trailingAnchor, constant: -4),
            toneStackView.bottomAnchor.constraint(equalTo: toneScrollView.bottomAnchor),
            toneStackView.heightAnchor.constraint(equalTo: toneScrollView.heightAnchor)
        ])

        // Add mood buttons
        for mood in Mood.allCases {
            let button = createMoodButton(mood: mood)
            toneStackView.addArrangedSubview(button)
        }

        mainStack.addArrangedSubview(toneScrollView)

        // Bottom utility bar
        bottomBar = UIStackView()
        bottomBar.axis = .horizontal
        bottomBar.spacing = 6
        bottomBar.distribution = .fill
        bottomBar.translatesAutoresizingMaskIntoConstraints = false
        bottomBar.heightAnchor.constraint(equalToConstant: 40).isActive = true

        // Next keyboard button
        nextKeyboardButton = createUtilityButton(title: "🌐")
        nextKeyboardButton.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)
        bottomBar.addArrangedSubview(nextKeyboardButton)
        nextKeyboardButton.widthAnchor.constraint(equalToConstant: 44).isActive = true

        // Space bar
        spaceButton = createUtilityButton(title: "space")
        spaceButton.addTarget(self, action: #selector(spacePressed), for: .touchUpInside)
        bottomBar.addArrangedSubview(spaceButton)

        // Delete button
        deleteButton = createUtilityButton(title: "⌫")
        deleteButton.addTarget(self, action: #selector(deletePressed), for: .touchUpInside)
        bottomBar.addArrangedSubview(deleteButton)
        deleteButton.widthAnchor.constraint(equalToConstant: 44).isActive = true

        // Return button
        returnButton = createUtilityButton(title: "return")
        returnButton.addTarget(self, action: #selector(returnPressed), for: .touchUpInside)
        bottomBar.addArrangedSubview(returnButton)
        returnButton.widthAnchor.constraint(equalToConstant: 64).isActive = true

        mainStack.addArrangedSubview(bottomBar)
    }

    // MARK: - Button Factories

    private func createMoodButton(mood: Mood) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle("\(mood.emoji) \(mood.displayName)", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = UIColor(red: 0.16, green: 0.16, blue: 0.29, alpha: 1.0)
        button.layer.cornerRadius = 10
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 14, bottom: 8, right: 14)
        button.tag = Mood.allCases.firstIndex(of: mood) ?? 0
        button.addTarget(self, action: #selector(moodTapped(_:)), for: .touchUpInside)
        return button
    }

    private func createUtilityButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.setTitleColor(.white.withAlphaComponent(0.8), for: .normal)
        button.backgroundColor = UIColor(red: 0.20, green: 0.20, blue: 0.33, alpha: 1.0)
        button.layer.cornerRadius = 8
        return button
    }

    // MARK: - Actions

    @objc private func moodTapped(_ sender: UIButton) {
        let mood = Mood.allCases[sender.tag]
        rewriteCurrentText(with: mood)
    }

    @objc private func spacePressed() {
        textDocumentProxy.insertText(" ")
    }

    @objc private func deletePressed() {
        textDocumentProxy.deleteBackward()
    }

    @objc private func returnPressed() {
        textDocumentProxy.insertText("\n")
    }

    // MARK: - Rewrite Logic

    private func rewriteCurrentText(with mood: Mood) {
        // Capture current text from the input field
        let beforeCursor = textDocumentProxy.documentContextBeforeInput ?? ""
        let afterCursor = textDocumentProxy.documentContextAfterInput ?? ""
        let fullText = beforeCursor + afterCursor

        guard !fullText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            showStatus("No text to rewrite", isError: true)
            return
        }

        showStatus("\(mood.emoji) Rewriting...", isError: false)
        setToneButtonsEnabled(false)

        Task {
            do {
                let rewritten = try await aiEngine.rewrite(text: fullText, mood: mood)

                await MainActor.run {
                    // Delete all existing text
                    deleteAllText()
                    // Insert rewritten text
                    textDocumentProxy.insertText(rewritten)
                    showStatus("Done! Text rewritten as \(mood.displayName)", isError: false)
                    setToneButtonsEnabled(true)

                    // Reset status after delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
                        self?.showStatus("Select a tone to rewrite your message", isError: false)
                    }
                }
            } catch {
                await MainActor.run {
                    showStatus(error.localizedDescription, isError: true)
                    setToneButtonsEnabled(true)
                }
            }
        }
    }

    /// Deletes all text in the current input field
    private func deleteAllText() {
        // Move to end of text
        if let after = textDocumentProxy.documentContextAfterInput {
            textDocumentProxy.adjustTextPosition(byCharacterOffset: after.count)
        }
        // Delete everything before cursor
        while textDocumentProxy.documentContextBeforeInput != nil &&
              !textDocumentProxy.documentContextBeforeInput!.isEmpty {
            textDocumentProxy.deleteBackward()
        }
    }

    // MARK: - UI Helpers

    private func showStatus(_ message: String, isError: Bool) {
        statusLabel.text = message
        statusLabel.textColor = isError
            ? UIColor(red: 1.0, green: 0.4, blue: 0.4, alpha: 0.9)
            : UIColor.white.withAlphaComponent(0.4)
    }

    private func setToneButtonsEnabled(_ enabled: Bool) {
        for view in toneStackView.arrangedSubviews {
            if let button = view as? UIButton {
                button.isEnabled = enabled
                button.alpha = enabled ? 1.0 : 0.5
            }
        }
    }
}
