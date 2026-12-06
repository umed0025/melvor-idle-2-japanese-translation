extends RefCounted

const BUILD_SETTING := "melvor2_japanese/supported_steam_build"
const MANIFEST := "appmanifest_3218350.acf"


static func supports_build(game_directory: String) -> bool:
    var expected := str(ProjectSettings.get_setting(BUILD_SETTING, ""))
    var directory := game_directory.replace("\\", "/").simplify_path().trim_suffix("/")
    var manifest := directory.get_base_dir().get_base_dir().path_join(MANIFEST)
    if expected.is_empty() or not FileAccess.file_exists(manifest):
        push_warning("Melvor Japanese display fixes disabled: Steam build could not be verified.")
        return false
    var contents := FileAccess.get_file_as_string(manifest)
    var build := RegEx.create_from_string("(?m)^\\s*\"buildid\"\\s+\"([0-9]+)\"").search(contents)
    var folder := RegEx.create_from_string("(?m)^\\s*\"installdir\"\\s+\"([^\"]+)\"").search(contents)
    if build == null or folder == null or build.get_string(1) != expected \
            or folder.get_string(1).nocasecmp_to(directory.get_file()) != 0:
        push_warning("Melvor Japanese display fixes disabled: unsupported Steam build or installation path.")
        return false
    return true
