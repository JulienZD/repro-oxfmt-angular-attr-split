# oxfmt: Angular binding value split over three lines on an i18n element

Repro for an oxfmt 0.81.0 bug in its native Angular formatter.

```sh
pnpm install
pnpm repro
```

`repro.sh` prints each file in `examples/` as written, then as oxfmt and Prettier format it. Neither tool has a config file here, so both run on their defaults. `.prettierignore` ignores everything, so a bare `oxfmt` or `prettier --write .` leaves the examples alone. `repro.sh` reads from stdin and skips that ignore file.

## What happens

On an element with an `i18n` attribute, oxfmt prints the content as written ([`angular-i18n-content-as-written`](https://github.com/oxc-project/oxc/blob/main/crates/oxc_formatter_htmlish/DIVERGENCES.md#angular-i18n-content-as-written)), so it can't wrap the text. When the line is too long and the last attribute is a binding (`[x]="expr"`), oxfmt splits that binding's value over three lines. The text stays glued to the closing quote:

```html
<span
  class="note"
  i18n
  [hidden]="
    false
  ">The quick brown fox jumps over the lazy dog, then runs back into the forest before sunset.</span>
```

The split can't bring the line under the print width, because the text after `">` is just as long as before.

## When it happens

All of these have to hold:

- The element has an `i18n` attribute.
- The element is inline, such as `<span>` or a custom element. A block element such as `<p>` breaks before its text instead.
- The text starts right after `>`, with no whitespace.
- The last attribute holds an Angular expression: a property binding, an event binding (`(click)`), a two-way binding (`[(ngModel)]`) or a structural directive (`*ngIf`). An interpolated value (`title="{{ name }}"`) is not split.
- With one attribute per line, the last line is still over the print width. If it fits, oxfmt stops there and leaves the value alone.

| Example | `i18n` | Last attribute | Value split |
| --- | --- | --- | --- |
| `bug-boolean-binding` | yes | `[hidden]="false"` | yes |
| `bug-expression-binding` | yes | `[title]="isOpen ? 'Close' : 'Open'"` | yes |
| `bug-event-binding` | yes | `(click)="toggle()"` | yes |
| `bug-two-way-binding` | yes | `[(ngModel)]="value"` | yes |
| `bug-structural-directive` | yes | `*ngIf="isOpen"` | yes |
| `ok-interpolated-last-attribute` | yes | `title="{{ name }}"` | no |
| `ok-static-last-attribute` | yes | `title="Note"` | no |
| `ok-without-i18n` | no | `[hidden]="false"` | no |

Without `i18n`, oxfmt moves `>` to the start of the next line (`\n  >The quick...`), as Prettier does. That break adds no whitespace to the content. With `i18n` it never takes that break, and breaks inside the binding instead.

Putting the text on its own line avoids it, since the content then starts with whitespace:

```html
<span class="note" i18n [hidden]="false">
  The quick brown fox jumps over the lazy dog, then runs back into the forest before sunset.
</span>
```

That changes the message, though. Angular hashes an `i18n` message's text as written, whitespace included, so without a custom ID (`i18n="@@id"`) the moved text gets a new ID and loses its existing translations.

## Expected

Keep the binding on one line. Either break before `>` as oxfmt does without `i18n`, which leaves the message untouched, or leave the long line as it is:

```html
<span class="note" i18n [hidden]="false"
  >The quick brown fox jumps over the lazy dog, then runs back into the forest before sunset.</span>
```
