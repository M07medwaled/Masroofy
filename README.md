## Authentication UI

The Authentication module provides the initial user interface for the Masroofy application. It includes the following screens:

### Pages
- **Login Screen (`login.dart`):** Provides the user login interface.
- **Sign Up Screen (`signup.dart`):** Provides the account registration interface.
- **Forgot Password Screen (`forgotpassword.dart`):** Allows users to enter their email to request a password reset.
- **Reset Link Sent Screen (`resetlinksent.dart`):** Displays a confirmation message after requesting a password reset and shows the submitted email address.

### Reusable UI Widgets
The following reusable widgets were created to maintain a consistent design across the authentication screens:

- **CustomAppBar (`customAppBar.dart`):** A reusable app bar with a customizable title and optional back button.
- **CustomButton (`customButton.dart`):** A reusable button component.
- **CustomFormFields (`customFormFields.dart`):** Groups form fields inside a styled container with consistent spacing and padding.
- **CustomTextField (`customTextfield.dart`):** A reusable text input field.
- **CustomGreenText (`customGreenText.dart`):** A reusable green text component for interactive or highlighted text.
- **CustomMixTextButton (`CustomMixTextButton.dart`):** Combines regular text with an interactive text button.
- **CustomWallet (`customWallet.dart`):** A reusable wallet-related UI component.

### Current Implementation
- Built the initial authentication screens and reusable UI components.
- Organized the authentication module using a feature-based folder structure.
- Focused on reusable components and consistent UI styling.
- Authentication screens are currently UI-focused and are not yet fully connected to the backend or authentication services.