# Kilocode Change Marking Guidelines

We are a fork of Roo. We regularly merge in the Roo codebase. To enable us to merge more easily, we mark all
our own changes with `deepflow_change` comments.

## Basic Usage

### Single Line Changes

For single line changes, add the comment at the end of the line:

```typescript
let i = 2 // deepflow_change
```

### Multi-line Changes

For multiple consecutive lines, wrap them with start/end comments:

```typescript
// deepflow_change start
let i = 2
let j = 3
// deepflow_change end
```

## Language-Specific Examples

### HTML/JSX/TSX

```html
{/* deepflow_change start */}
<CustomKiloComponent />
{/* deepflow_change end */}
```

### CSS/SCSS

```css
/* deepflow_change */
.deepflow-specific-class {
	color: blue;
}

/* deepflow_change start */
.another-class {
	background: red;
}
/* deepflow_change end */
```

## Special Cases

### Kilocode specific file

- if the filename or directory name contains deepflow no marking with comments is required
- if the file lives inside of the jetbrains/ or cli/ root folder, no marking with comments is required

### New Files

If you're creating a completely new file that doesn't exist in Roo, add this comment at the top:

```
// deepflow_change - new file
```
