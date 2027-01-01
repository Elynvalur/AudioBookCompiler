# Audiobook Compiler

A free, open source app that combines your audio files into a single audiobook.

![Audiobook Compiler on macOS](docs/screenshot.png)

> **Status:** In development, currently macOS only.

## Why?

There used to be several apps for this, but most of the ones I've found are paid now. Audiobook Compiler is meant to be a free alternative.

## Features

- Combine multiple audio files into one audiobook
- Quickly inline rename and reorder chapters
- Group several files into a single chapter
- Add a cover and metadata (title, author, genre)
- Preview your tracks before compiling
- Save your work as a project file (`.abproj`)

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