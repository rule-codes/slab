# slab

Use this package when you need a fixed-capacity container of ~Copyable or Copyable elements that hands out an index on insertion and keeps every element at that index until it is removed, such as a table of live handles, connections or tasks addressed by slot.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/slab", branch: "main")`
- `.product(name: "Slab", package: "slab")`
- `.product(name: "Slab Inline", package: "slab")`

## Products

- `Slab` (library)
- `Slab Inline` (library)

## Traits

- `Finite`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Slab

- `Slab` (typealias)
- `__Slab` (struct)
- `__Slab.Error` (enum)

### Slab_Inline

- `__Slab.Inline` (typealias)
