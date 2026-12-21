# SpendWise

A mobile-first Flutter prototype based on the four SpendWise Figma screens.

## Run on Flutter Web

Install the stable Flutter SDK and Chrome, then run these commands from this folder.

```sh
flutter pub get
flutter run -d chrome
```

## Try the app

1. Start from the welcome screen and select **Get started**.
2. Review the dashboard and use **Add income** or **Add expense** to record a transaction.
3. Open **Expense categories**, select a category to add an expense, or use the arrow to open **Monthly Summary**.
4. Select a month to see its income, expenses, net total and spending breakdown. Use the back arrows to return.

The app includes fictional transactions for August and September 2026. User-entered transactions are stored in memory for the current session. Amounts use USD. The overall balance includes a fictional opening balance of $580,000. Monthly totals are calculated from transactions for the selected month.
