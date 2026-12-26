# Provider sign-in

Example: `kelivo provider enable "Nous Research"`

Enabling an OAuth account makes it available for use. Open its provider settings to sign in. For Nous Research, open the authorization page or enter the displayed code at the verification URL.

Only API-key providers with an empty key offer the **Enter API key** action. OAuth accounts manage their credentials and endpoint through sign-in. Never ask for an OAuth token or a device code in chat.

If a saved provider has conflicting account details, you can disable it with `kelivo provider disable "Nous Research"`. Use the provider ID when names overlap. Disabling keeps the saved account and removes its model selections. Review any approval prompt before confirming. You cannot re-enable a conflicting provider or edit its credentials through app control.
