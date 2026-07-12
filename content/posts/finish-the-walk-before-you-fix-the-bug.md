+++
title = "Agents as Beta Users"
date = 2026-05-08T08:00:00-07:00
draft = false
description = "As agents get better at computer use, using agents as beta users helps to quickly uncover friction."
tags = ["ai", "developer-workflows", "engineering", "dogfooding"]
+++

Agents are becoming capable enough at computer use to beta-test a product. Given access, a goal, and a defined user perspective, an agent can work through an interface and record bugs, confusing interactions, and places where the experience conflicts with that perspective. Repeating the journey with different perspectives can expose problems that one test pass misses.

I use agents as beta users through a four-step loop:

1. **Choose a perspective.** Give the agent a persona, a goal, and only the context that user would reasonably have. A useful dogfood run begins with the person using the product, not a generic instruction to find bugs. I might ask one agent to apply for a job as a first-time candidate, another to return as an experienced user trying to move quickly, and another to act as an employer managing applicants. Each run follows a real goal and exposes different assumptions in the same interface.
2. **Walk the product.** Let it complete the journey before changing the application underneath it.
3. **Write a friction log.** Record what happened in a semi-structured form another person can evaluate. I use a lightweight version of [Stripe's friction-log format](https://mikebifulco.com/posts/how-stripe-uses-friction-logs): the user's goal, the route taken, what happened, what they expected, and the evidence captured. Screenshots, exact errors, and short reproduction paths give the next person something to inspect. The agent should also distinguish product friction from a broken test environment and state what remains uncertain.
4. **Stop at the report.** File the finding and leave diagnosis and repair to a separate agent. Just like a human beta user reports a problem and hands it back to the product team, the dogfood agent should stop at the same boundary. Changing the application during the walk destroys the stable journey, encourages the agent to defend its first diagnosis, and turns every observation into backlog work before anyone decides whether it matters.
