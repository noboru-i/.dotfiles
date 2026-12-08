-- Flutter SDK plugin for mise (vfox tool plugin).
-- Installs the official SDK archives and reads FVM's .fvmrc as an idiomatic
-- version file, so projects pinned with FVM work with mise as well.
PLUGIN = {
    name = "flutter",
    version = "0.1.0",
    description = "Flutter SDK, reading FVM's .fvmrc",
    homepage = "https://flutter.dev",
    license = "MIT",
    legacyFilenames = { ".fvmrc" },
}
