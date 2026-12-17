import Foundation

extension Error {
    /// Plain-language text for showing an error. The app's own errors already say what
    /// happened in words; system errors ("SwiftDataError error 1") become a calm next step.
    var friendlyMessage: String {
        if self is RepositoryError || self is ScreenshotReadError || self is RecipeTextParsingError,
           let text = (self as? LocalizedError)?.errorDescription {
            return text
        }
        return "Please try again."
    }
}
