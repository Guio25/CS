# Object-Oriented Design — Seminar: Functional Programming in Java

## About the seminar

The seminar shows how the functional features introduced in **Java 8** make code more flexible and concise, and how they change the way some classic object-oriented design patterns are written.

## Contents

| Section                                      | Topics                                                                                                                                                                                                                                   |
| -------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Lambda expressions**                       | A running example (a farmer filtering apples in his inventory) that shows how to cope with changing requirements: from duplicated methods, to a predicate interface, anonymous classes, and finally lambdas (behaviour parameterisation) |
| **Functional interfaces**                    | What a functional interface is and why it is the type of a lambda; the common ones provided by Java 8 (such as `Predicate`)                                                                                                              |
| **Streams**                                  | Processing collections declaratively, with the stream doing the iteration                                                                                                                                                                |
| **Stream operations**                        | Intermediate vs terminal operations, and rewriting loop-based code in a stream-based style                                                                                                                                               |
| **Refactoring code**                         | A worked example of refactoring existing code to use lambdas and streams                                                                                                                                                                 |
| **Refactoring design patterns with lambdas** | The Strategy pattern (a validation example), the Composite pattern and the Decorator pattern expressed with lambdas                                                                                                                      |
| **Conclusion**                               | Lambdas are not always the right choice: they work great when the behaviour is simple, but when it has state or needs several methods, the object-oriented solution remains the best choice                                              |

## References (cited in the slides)

- Richard Warburton, *Java 8 Lambdas*, 2014.
- Raoul-Gabriel Urma, Mario Fusco and Alan Mycroft, *Java 8 in Action: Lambdas, Streams, and Functional-style Programming*.
- Venkat Subramaniam, *Refactoring to Functional Style in Java 8: Applying the Decorator Pattern*.
