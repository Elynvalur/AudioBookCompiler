# Audiobook Compiler

![Status](https://img.shields.io/badge/status-in%20development-orange)
![Release](https://img.shields.io/badge/release-not%20yet%20released-lightgrey)
![Platform](https://img.shields.io/badge/platform-macOS-blue)
![Flutter](https://img.shields.io/badge/built%20with-Flutter-02569B?logo=flutter&logoColor=white)

A free, open source app that combines your audio files into a single audiobook.

![Audiobook Compiler on macOS](docs/screenshot.png)

## Why?

There used to be several apps for this, but most of the ones I've found are paid now. Audiobook Compiler is meant to be a free alternative.

## Features and ToDos

- [ ] Combine multiple audio files into one audiobook
- [ ] Quickly inline rename and reorder chapters
- [ ] Group several files into a single chapter
- [ ] Add a cover and metadata (title, author, genre)
- [ ] Prelisten your tracks before compiling
- [ ] Save your work as a project file (`.abproj`)

## Getting Started

You need a Mac with the [Flutter SDK](https://docs.flutter.dev/get-started) and Xcode installed.

```bash
git clone https://github.com/Elynvalur/AudioBookCompiler.git
cd audio_book_compiler
flutter pub get
flutter run -d macos
```

## Roadmap

- [ ] Windows support
- [ ] Web support

## Feedback

Ideas and bug reports are welcome. Please [open an issue](https://github.com/USERNAME/audio_book_compiler/issues).

## License

To be released under the [GPL-3.0 License](LICENSE).