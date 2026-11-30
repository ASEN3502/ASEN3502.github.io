---
title: Choosing a Programming Language
parent: Guides
nav_order: 4
---

# Choosing a Programming Language

This course uses MATLAB, but the algorithms in it do not belong to any language. Gauss elimination, Newton-Raphson, and Runge-Kutta are the same ideas whether you write them in MATLAB, Python, Julia, C/C++, or Rust. At some point, on a project team, in research, or at a job, you will get to choose (or at least argue for) the language. This page is about how to make that choice.

The short version: **there is no best language, only a best language for a particular job, team, and moment.** Also, in the age of large language models, you can switch!

The information below is subjective and based on Dr. Sunberg's experience.

## Questions to Ask

Roughly in order of importance:

1. **Does it have the tools for the job?** If you are doing numerical computation, does the language have the features you need? Can it represent vectors and/or matrices efficiently? Does it have an optimization package or an advanced ODE integration library? Can it plot the output data?
2. **Will it be easy for the team to maintain?** Can other team members read this language and make changes, or will they want to re-write the code?
3. **Will it be easy for the customer to run?** If the software is a product, can the final user get and run it easily (ideally without paying for a license they don't already have)?
4. **Where does the program need to run?** If the code is for engineering analysis, use something high-level like Python or Julia. If the program will run on a small microcontroller, you will usually use C. That being said, it is often useful to prototype code in an easy-to-understand language and then re-write or automatically translate/cross-compile it for production.
4. **Does it match the existing codebase?** This is the same principle as in the [Code Style and Documentation]({% link guides/code-style-and-documentation.md %}) guide: follow the surrounding code. If your team's simulation is 50,000 lines of C, it is not worth it to add one function in python with all of the overhead that comes with it. That being said, this question can lead teams to become stuck with obsolete code. It is usually not worth it to replace well-tested and maintained core code, but large language models have altered the cost-benefit analysis of switching languages, and it may be worth it to replace poorly-maintained legacy code.
5. **Does it have the performance for the job?** In some cases, you will need analysis code that runs fast to do big calculations. In this case, it is much more important to use better algorithms than to have a faster language, and many calculations boil down to linear algebra, and most languages that you consider will have fast linear algebra routines. In other cases you will need flight code that always executes on time. This is a highly specialized discipline, but you will usually use a compiled language like Rust/C/C++.
6. **How well do you know it?** This one should be the least important! Once you are familiar with a couple of languages, it is easy to pick up another, and LLMs are excellent at teaching and translating code and ideas.

## Comparison

The following table is a rough comparison of several programming languages using a few criteria important for computing in Aerospace engineering. Below the table are drop downs with notes on each aspect.

{% include language_comparison.html %}

