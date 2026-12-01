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

---
---

## Home Dashboard

The Home module provides an overview of the user's financial activities and current financial status.

### Page
- **Home View (`home_view.dart`):** Displays the main financial dashboard, including the user's balance, income, expenses, monthly budget, and recent transactions.

### Reusable UI Widgets
- **Balance Card (`balance_card.dart`):** Displays the user's current balance.
- **Income & Expenses Card (`income_expenses_card.dart`):** Displays income and expense summaries.
- **Monthly Budget Card (`monthly_budget_card.dart`):** Displays monthly budget information.
- **Recent Transaction Item (`recent_transaction_item.dart`):** Displays individual recent transactions.

### Data Model
- **Transaction Model (`transaction_model.dart`):** Represents transaction data shared between the Home and Transactions modules.

### Current Implementation
- Created the Home dashboard UI.
- Divided the dashboard into reusable and independent widgets.
- Integrated the shared Custom AppBar and Bottom Navigation Bar.
- Organized the Home module using a feature-based folder structure.

---

## Transactions UI

The Transactions module provides an interface for viewing and managing financial transaction records.

### Page
- **Transactions View (`transactions_view.dart`):** Displays the user's transactions in an organized list.

### Current Implementation
- Created the Transactions screen UI.
- Integrated the shared transaction model.
- Connected the screen to the main application navigation.
- Reused shared application components to maintain consistent UI styling.

---

## Add Transaction UI

The Add Transaction module provides an interface for adding income and expense transactions.

### Pages
- **Add Transaction View (`add_transaction_view.dart`):** Provides the form for entering transaction details.
- **Add Category View (`add_category_view.dart`):** Provides an interface for adding new transaction categories.

### Reusable UI Widgets
- **Amount Input (`amount_input.dart`):** Handles transaction amount input.
- **Category Selector (`category_selector.dart`):** Allows users to select a transaction category.
- **Date Selector (`date_selector.dart`):** Allows users to select the transaction date.
- **Transaction Form Button (`transaction_form_button.dart`):** Provides the form submission button.
- **Transaction Type Selector (`transaction_type_selector.dart`):** Allows users to choose between Income and Expense.

### Current Implementation
- Created the Add Transaction screen UI.
- Separated transaction form components into reusable widgets.
- Implemented transaction type selection.
- Added category selection and date selection interfaces.
- Created the Add Category screen.
- Implemented a `CategoryData` model to pass category information between screens.

---

## Profile UI

The Profile module provides an interface for displaying user information and managing profile-related settings.

### Page
- **Profile View (`profile_view.dart`):** Displays the user's profile information, financial details, settings, and reminders.

### Reusable UI Widgets
- **Profile Header (`profile_header.dart`):** Displays the user's profile information.
- **Initial Balance Card (`initial_balance_card.dart`):** Displays the initial account balance.
- **Profile Settings Card (`profile_settings_card.dart`):** Groups profile settings.
- **Profile Menu Item (`profile_menu_item.dart`):** Provides reusable menu items for profile options.
- **Profile Logout Button (`profile_logout_button.dart`):** Provides the logout interface.
- **Reminders Card (`reminders_card.dart`):** Displays the reminders section.
- **Reminder Item (`reminder_item.dart`):** Displays individual reminder information.

### Current Implementation
- Created the Profile screen UI based on the provided Figma design.
- Divided the screen into independent reusable widgets.
- Reused the shared Custom AppBar.
- Organized profile-related components inside the Profile feature.
- Focused on maintaining consistent styling and improving code reusability.

---

## Core Components

The Core module contains shared components used across different application features.

### Reusable Widgets
- **Custom AppBar (`customAppBar.dart`):** A shared app bar with a customizable title and optional icon and callback.
- **Custom Bottom Navigation Bar (`custom_bottom_navigation_bar.dart`):** A reusable bottom navigation component for navigating between the main application sections.

### Current Implementation
- Created shared UI components to avoid code duplication.
- Reused common widgets across multiple screens.
- Maintained consistent navigation and application styling.

---

## Main Application Navigation

The application includes a custom bottom navigation bar that provides access to the main sections:

- **Home:** Displays the financial dashboard.
- **Transactions:** Displays transaction history.
- **Add Transaction:** Opens the transaction creation screen.
- **Profile:** Displays user profile and settings.

The navigation components are designed to provide a consistent navigation experience across the application.

---

## Current Project Status

- Completed the initial UI implementation of the Authentication module.
- Developed the Home Dashboard UI.
- Developed the Transactions screen UI.
- Created the Add Transaction and Add Category screens.
- Developed the Profile screen UI.
- Created reusable widgets for different application features.
- Organized the project using a feature-based folder structure.
- Implemented shared navigation and application components.

**Note:** The current development focuses primarily on the UI layer. Backend integration, database connectivity, and complete business logic are planned for future development.

---
---

## Additional Development & Enhancements

This section documents the additional development, UI improvements, and code organization carried out after the initial implementation.

### Authentication
- Updated the Login screen UI.

### Home Dashboard
- Updated the Home screen and its integration with other application features.

### Profile
- Enhanced the Profile screen.
- Integrated navigation to the Category Management screen.

### Category Management
- Created a dedicated Category Management screen (`category_view.dart`).
- Added a Category Model (`category_model.dart`).
- Organized category-related files into a separate Category feature.
- Integrated the existing Add Category screen.
- Added an Edit Category screen.
- Implemented category creation, editing, and deletion interactions.
- Added a delete confirmation dialog.
- Added an empty state for categories.
- Improved category list design with colored side indicators.

### Transactions Enhancements
- Improved the Transactions screen UI.
- Added transaction search functionality.
- Added transaction filtering functionality.
- Created a dedicated Transaction Filter Button.
- Created a Transaction Filter Sheet.
- Added filtering options for transaction type, category, timeframe, custom date range, and amount range.
- Created an Edit Transaction screen.
- Improved transaction list item presentation.

### Code Organization & Integration
- Reorganized Add Transaction-related files into the Transactions feature.
- Moved category-related functionality into a dedicated Category feature.
- Reorganized reusable transaction form widgets.
- Improved navigation and integration between application features.
- Continued using reusable components and the existing feature-based architecture.

### Development Status
- Implemented the additional UI screens and interactions.
- Improved the organization and separation of application features.
- Extended the existing application without replacing the initial implementation.
- Backend integration and persistent storage remain separate development tasks where not yet implemented.



### Edit Transaction Screen
- Restored the original Edit Transaction screen UI and layout.
- Preserved the existing transaction editing functionality.
- Integrated the reusable `DeleteConfirmationDialog` instead of the default `AlertDialog`.
- Added a dynamic deletion confirmation message displaying the transaction amount and category.
- Preserved input validation for amount, description, and category.

### Categories Management Screen
- Integrated the reusable `DeleteConfirmationDialog` into the category deletion process.
- Added the selected category name to the deletion confirmation message.
- Preserved the existing category management functionality:
    - Add Category.
    - Edit Category.
    - Delete Category.
- Kept the existing UI design unchanged.

### Delete Confirmation Dialog
- Updated the reusable `DeleteConfirmationDialog` widget.
- Added a background blur effect using `BackdropFilter` and `ImageFilter.blur`.
- Applied blur with `sigmaX: 5` and `sigmaY: 5`.
- Preserved the original dialog design, colors, buttons, and layout.
- Made the blur effect reusable across different screens.


---
---