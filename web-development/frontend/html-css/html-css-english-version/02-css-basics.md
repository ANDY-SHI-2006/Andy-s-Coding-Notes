[<- Previous: html basics](01-html-basics.md) | [Next: box model and layout ->](03-box-model-and-layout.md)

# 2 CSS Basics

CSS (Cascading Style Sheets) is used to style and layout HTML elements. It controls colors, fonts, spacing, positioning, and responsiveness.

## 2.1 Ways to Include CSS

There are three ways to apply CSS to an HTML document:

### 2.1.1 Inline Styles

Styles are written directly inside the HTML tag using the `style` attribute. Separate multiple declarations with semicolons (e.g. `style="color: red; font-size: 26px;"`) — keeping the trailing semicolon is good practice. See the combined demo in 2.1.2 (the red paragraph is set inline).

**Pros:**

- Quick for testing
- Overrides other styles (high priority)

**Cons:**

- Hard to maintain
- Cannot reuse styles
- Mixes content and presentation

> **Best Practice:** Avoid inline styles in production code. Use them only for quick testing or dynamic JavaScript styling.

### 2.1.2 Internal (Embedded) Styles

Styles are placed inside a `<style>` tag in the HTML `<head>`.

First, the anatomy of a CSS rule (CSS comments use `/* */`):

```css
p {                  /* Selector: decides what to style */
    color: red;      /* Declaration = property: value; */
    font-size: 24px; /* Declarations are separated by semicolons */
}
```

The combined demo below compares inline and internal styles side by side:

```html
<style>
    /* Internal styles: inside the <style> tag, apply to every <p> */
    p {
        color: #2563eb;
        font-size: 20px;
    }
</style>
<!-- Inline style: written in the tag's style attribute, higher priority -->
<p style="color: #dc2626;">Inline style — red, written on the tag itself.</p>
<p>Internal style — blue, written in the &lt;style&gt; tag.</p>
```
![[ch2-css-methods.png]]

**Pros:**

- Styles are centralized in one file
- Good for single-page demos

**Cons:**

- Cannot share across multiple HTML files
- File becomes larger

### 2.1.3 External Styles

Styles are written in a separate `.css` file and linked using `<link>`.

```html
<!-- index.html -->
<!DOCTYPE html>
<html>
<head>
    <link rel="stylesheet" href="styles.css">
</head>
<body>
    <p>This paragraph is styled by external CSS.</p>
</body>
</html>
```

```css
/* styles.css */
p {
    color: red;
    font-size: 24px;
}
```

**Pros:**

- Reusable across multiple pages
- HTML and CSS are separated
- Browser can cache the CSS file

**Cons:**

- Requires an extra HTTP request

> **Best Practice:** Use external stylesheets for all production websites.

### 2.1.4 CSS Units and Values

CSS declarations need a unit or value type. The most common ones are length units and color values.

#### 2.1.4.1 Length Units

| Unit | Relative to | Typical Use |
|------|-------------|-------------|
| `px` | Screen pixels | Fixed sizes, borders |
| `%` | Parent element | Fluid widths and heights |
| `em` | Font size of the parent element | Scalable typography and spacing |
| `rem` | Font size of the root element (`<html>`) | Consistent scaling across the page |

```css
html { font-size: 16px; }

.parent { font-size: 20px; }
.child  { font-size: 1.5em; }   /* 30px, relative to parent */
.root-scaled { font-size: 1.5rem; } /* 24px, relative to html */
```

> **Tip:** Use `rem` for font sizes and `px` for borders to keep layouts predictable.

#### 2.1.4.2 Color Values

| Notation | Example | Description |
|----------|---------|-------------|
| Keyword | `red`, `black`, `transparent` | Predefined named colors |
| `rgb()` | `rgb(255, 0, 0)` | Red, green, blue channels (0–255) |
| `rgba()` | `rgba(255, 0, 0, 0.5)` | RGB plus an alpha channel (0–1) |
| Hex | `#ff0000` or `#f00` | Hexadecimal shorthand or full form |

```css
.keyword { color: red; }
.rgb     { color: rgb(255, 0, 0); }
.rgba    { color: rgba(255, 0, 0, 0.5); }
.hex     { color: #ff0000; }
```

## 2.2 CSS Selectors

Selectors determine which HTML elements a CSS rule applies to.

### 2.2.1 Basic Selectors

| Selector | Example | Targets |
|----------|---------|---------|
| **Element** | `p` | All `<p>` elements |
| **Class** | `.highlight` | All elements with `class="highlight"` |
| **ID** | `#header` | The element with `id="header"` |
| **Universal** | `*` | All elements |

**Usage notes:**

- The **element selector** has the widest reach; its typical use is style initialization — e.g. `a { text-decoration: none; }` removes the default underline from every link.
- **ID selectors** mainly serve to locate a unique element for JavaScript; prefer class selectors for styling (see the id-uniqueness note in Chapter 1).

The demo below lets each selector hit a different element so the effects are visible at a glance:

```html
<style>
    /* Element selector: every <p> turns blue */
    p { color: #2563eb; }
    /* Class selector: yellow background */
    .highlight { background-color: #fef08a; }
    /* ID selector: larger font size */
    #header { font-size: 24px; }
</style>
<h2 id="header">ID selector: larger heading.</h2>
<p>Element selector: blue text.</p>
<p class="highlight">Class selector: yellow background.</p>
```
![[ch2-selectors.png]]

#### 2.2.1.1 Class and ID Naming Rules

- Use only letters, digits, hyphens (`-`), and underscores (`_`).
- The name **must not start with a digit**.
- Names are case-sensitive (`.Box` and `.box` are different).
- Choose names that describe the element's purpose, not its appearance.
- Prefer hyphens (`main-nav`) over camelCase (`mainNav`) — hyphens are the convention in HTML/CSS.

```html
<!-- Good -->
<div class="main-nav"></div>
<div id="search-form"></div>

<!-- Bad -->
<div class=".1box"></div>      <!-- starts with a digit -->
<div class="red-text"></div>  <!-- describes appearance, not purpose -->
```

#### 2.2.1.2 Multiple Classes on One Element

Separate class names with spaces to reuse common styles.

```html
<p class="text-box text-red">A paragraph with two classes.</p>
```

```css
.text-box {
    border: 1px solid #ccc;
    padding: 10px;
}

.text-red {
    color: red;
}
```

#### 2.2.1.3 Universal Selector Use Case

Use `*` mainly to reset default browser margins and paddings. Avoid styling all elements directly (e.g. setting colors or borders) because it is hard to override and can slow down rendering.

```css
/* Recommended reset only */
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}
```

> **Note:** An ID should be unique within a page. A class can be reused on multiple elements.

### 2.2.2 Combinator Selectors

| Selector | Syntax | Meaning |
|----------|--------|---------|
| **Descendant** | `div p` | All `<p>` inside `<div>` (at any depth) |
| **Child** | `div > p` | All `<p>` that are direct children of `<div>` |
| **Adjacent Sibling** | `h1 + p` | The first `<p>` immediately following an `<h1>` |
| **General Sibling** | `h1 ~ p` | All `<p>` that follow an `<h1>` (same parent) |

```html
<style>
    /* Descendant: every <p> at any depth inside div turns red */
    div p { color: #dc2626; }
    /* Child: only <p> that are direct children of div turn blue and bold (same specificity, declared later so it wins) */
    div > p { color: #2563eb; font-weight: bold; }
    /* Adjacent sibling: the first <p> right after <h2> gets a yellow background */
    h2 + p { background-color: #fef08a; }
    /* Grouping: h2 and h3 share the same font */
    h2, h3 { font-family: Arial, sans-serif; }
</style>
<div>
    <p>Direct child — blue &amp; bold (div &gt; p).</p>
    <section>
        <p>Nested grandchild — red only (div p).</p>
    </section>
</div>
<h2>Section Title</h2>
<p>Adjacent sibling — yellow background (h2 + p).</p>
<p>Second paragraph — no highlight.</p>
```
![[ch2-combinators.png]]

### 2.2.3 Grouping Selector

Separate multiple selectors with commas to apply the same declarations to all of them. See the `h2, h3 { ... }` rule in the 2.2.2 demo: one rule gives both heading levels the same font.

### 2.2.4 Intersection Selector

Select elements that match multiple conditions simultaneously.

```css
/* Only <div> elements that ALSO have class="active" */
div.active {
    border: 2px solid green;
}

/* Only <p> elements inside <section> that have class="intro" */
section p.intro {
    font-size: 18px;
}
```

### 2.2.5 Attribute Selectors

Attribute selectors target elements based on the presence or value of an HTML attribute.

| Selector | Example | Targets |
|----------|---------|---------|
| `[attr]` | `[target]` | Elements that have the attribute |
| `[attr=val]` | `[type="text"]` | Elements whose attribute exactly matches the value |
| `[attr^=val]` | `[href^="https"]` | Elements whose attribute value starts with the string |
| `[attr$=val]` | `[src$=".png"]` | Elements whose attribute value ends with the string |
| `[attr*=val]` | `[title*="note"]` | Elements whose attribute value contains the string |

```css
/* Has a target attribute */
a[target] {
    color: purple;
}

/* Exact value match */
input[type="text"] {
    border: 1px solid gray;
}

/* Starts with */
a[href^="https"] {
    color: green;
}

/* Ends with */
img[src$=".svg"] {
    width: 24px;
}

/* Contains */
[title*="tips"] {
    cursor: help;
}
```

## 2.3 Style Inheritance

Some CSS properties are automatically inherited by child elements from their parent.

**Inherited properties** (typical examples):
- `color`
- `font-family`
- `font-size`
- `line-height`
- `text-align`

**Non-inherited properties** (typical examples):
- `background-color`
- `border`
- `margin`
- `padding`
- `width` / `height`

In the demo below, text color and font are inherited by the `<p>` elements, while the border is not:

```html
<style>
    body {
        color: #1e3a8a;              /* Inherited: text color of all children */
        font-family: Georgia, serif; /* Inherited: font */
    }
    .card {
        border: 2px solid #60a5fa;   /* Not inherited: children get no border */
        padding: 10px;
        margin: 8px 0;
    }
    .override {
        color: #dc2626;             /* Children can override inherited values */
        font-family: Arial, sans-serif;
    }
</style>
<div class="card">
    <p>Inherited: dark blue Georgia text comes from body.</p>
    <p class="override">Overridden: red Arial set on this paragraph.</p>
</div>
```
![[ch2-inheritance.png]]

> **Tip:** You can force inheritance using the `inherit` keyword: `border: inherit;`

## 2.4 The Cascade and Specificity

When multiple CSS rules target the same element, the browser uses a priority system to decide which rule wins.

### 2.4.1 Cascade Rule (Source Order)

When two rules have the **same specificity**, the one that comes **later** in the CSS wins.

```css
p { color: red; }
p { color: blue; }   /* This wins — same specificity, declared later */
```

### 2.4.2 Specificity (Selector Weight)

Specificity is calculated as a three-digit score: `(ID count, Class count, Element count)`.

| Selector | Specificity | Calculation |
|----------|-------------|-------------|
| `p` | `0,0,1` | 1 element |
| `.active` | `0,1,0` | 1 class |
| `#nav` | `1,0,0` | 1 ID |
| `div p` | `0,0,2` | 2 elements |
| `div .active` | `0,1,1` | 1 class + 1 element |
| `#nav a:hover` | `1,1,1` | 1 ID + 1 class + 1 element |

**Comparison rules:**
1. Compare the first number (ID count) — higher wins.
2. If tied, compare the second number (class count) — higher wins.
3. If tied, compare the third number (element count) — higher wins.

When several rules hit the same element, the one with the highest specificity wins:

```html
<style>
    p { color: #16a34a; }          /* 0,0,1 — element selector */
    .highlight { color: #2563eb; } /* 0,1,0 — a class beats an element */
    #intro { color: #dc2626; }     /* 1,0,0 — the ID is highest and wins */
</style>
<p id="intro" class="highlight">Red — the ID selector wins (1,0,0).</p>
<p class="highlight">Blue — a class (0,1,0) beats an element (0,0,1).</p>
<p>Green — only the element selector matches here.</p>
```
![[ch2-specificity.png]]

> **Important:** Inline styles (`style="..."`) have higher specificity than any selector. Use `!important` only as a last resort.

### 2.4.3 Specificity Quick Reference

| Source | Specificity | When it wins |
|--------|-------------|--------------|
| `!important` | Highest | Overrides everything (avoid when possible) |
| Inline style (`style="..."`) | Very high | Overrides most selectors |
| ID selector (`#id`) | High | Beats classes and elements |
| Class / pseudo-class / attribute | Medium | Beats element selectors |
| Element selector (`p`, `div`) | Low | Beaten by everything above |
| Universal selector (`*`) | Very low (0,0,0) | Only beats inherited styles |
| Inherited styles | Lowest | Overridden by any style set directly on the element |

## 2.5 Best Practices

| Do | Don't |
|----|-------|
| Use external stylesheets for production | Use inline styles for main styling |
| Use class selectors for reusable styles | Overuse ID selectors (hard to override) |
| Keep selectors as simple as possible | Create deeply nested selectors (`div > ul > li > a`) |
| Use meaningful class names (`.nav`, `.btn`) | Use meaningless names (`.a`, `.b`, `.c`) |
| Understand specificity before using `!important` | Use `!important` to fix specificity mistakes |

### 2.5.1 Property Writing Order

Writing properties in a consistent order makes stylesheets easier to read and maintain. A common order is:

| Order | Category | Typical Properties |
|-------|----------|--------------------|
| 1 | Layout | `display`, `position`, `float`, `clear`, `z-index` |
| 2 | Box model | `width`, `height`, `margin`, `padding`, `border`, `box-sizing` |
| 3 | Background & color | `background`, `color`, `opacity` |
| 4 | Typography | `font`, `line-height`, `text-align`, `letter-spacing` |
| 5 | Visual effects | `box-shadow`, `transform`, `transition`, `animation` |

```css
.card {
    /* Layout */
    display: flex;
    position: relative;

    /* Box model */
    width: 300px;
    height: 200px;
    margin: 10px;
    padding: 20px;
    border: 1px solid #ccc;

    /* Background & color */
    background-color: #fff;
    color: #333;

    /* Typography */
    font-size: 16px;
    line-height: 1.5;

    /* Visual effects */
    box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
}
```

**Summary Mnemonic**
- **CSS** = "Cascading Style Sheets — the clothes of the web"

[<- Previous: html basics](01-html-basics.md) | [Next: box model and layout ->](03-box-model-and-layout.md)
