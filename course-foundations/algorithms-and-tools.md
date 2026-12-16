---
title: List of Algorithms and Tools
parent: Course Foundations
nav_order: 3
---

# List of Algorithms and Tools

Candidate algorithms and other specific tools (things that are not algorithms) covered in the course. These are specific elements to support the broad items on the [Topics, Concepts, and Skills page](topics-concepts-and-skills). The table shows how important it is that the course cover each one and whether it was taught in each semester.

Professors should have wide latitude to include, skip, or add topics based on their interest and expertise, as long as they attend to the [Course Learning Objectives](Claude: fill in) and [Topics, Concepts, and Skills](topics-concepts-and-skills) and cover the algorithms and tools marked essential here.

Below the table are retrospective notes on the coverage for each semester.

{% include algorithms_and_tools_table.html %}

# Notes

## Fall 2026 (Sunberg)

Based on my expertise and interest, I added some constrained optimization and neural network icing on top of the cake, mostly at the expense of differential equations (e.g. BVP coverage was very abbreviated). I originally thought that Lagrange multipliers would be too difficult for them, but Claude helped me come up with good examples, and the KKT conditions actually make great test questions that I think they were able to grasp. I originally wanted to focus on interior penalty methods for constraints, but I settled on augmented Lagrange instead because that more directly yields the Lagrange multipliers, and I think that was a good choice. 

For neural networks, I introduced the idea of an MLP as an extreme version of nonlinear regression and introduced the idea of computational graphs and backpropagation for finding the derivatives. This was probably a stretch for most students and is difficult to assess. Many probably didn't understand it, but I think it will be very useful to know the basics of these models in their future. I told everyone that by the end of class they would train a neural network, and they all did on the last homework (with Matlab's `fitrnet`).

In general, I think the labs were a bit longer than optimal, and the biggest thing I wish I could change is how they worked on the lab. I think there were many cases where it was trivial for one student in the group and others in the group who simply didn't understand and little communication between them. Instead of splitting up the lab or just having one person do it, they should do some version of [pair programming](https://asen3502.com/guides/lab-collaboration.html).

I assessed via written exams including hand-writing Matlab code. I would do more writing Matlab on the exams and try to give them quicker self-assessments of this, e.g. an individual "exit-quiz" for each lab that has them write a simplified version of the code they wrote in the lab. With my course set-up in the fall, I think it would be possible to pass the course without understanding how to write any of the algorithms in Matlab - this should be fixed.
