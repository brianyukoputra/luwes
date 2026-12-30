# Evidence

Strong means a controlled experiment tested this directly. Moderate means observation, a small sample, or a test on another kind of device. Indirect means the finding is close, but this exact pattern was not tested.

| Rule | Default | Finding | Evidence |
| --- | --- | --- | --- |
| Touch size | `LTarget.base`, 58 dp | 9.2 mm is enough for single taps and 9.6 mm for repeated taps with a thumb [1] | Strong |
| Controls at the screen edge | `LTarget.edge`, 64 dp | Touch accuracy is 7 mm at the center of the screen and 12 mm at the corners. Rows at the edge should be 9 to 10 mm tall [2] | Moderate |
| Walking mode | `LTarget.walking`, 88 dp | Only 14 mm buttons keep errors low while walking [3] | Strong |
| Controls at the bottom | `LScreen` | Moving UI elements toward the thumb improves reach on a 5.9 inch screen, 35 participants [4] | Moderate |
| Left and right | `LHand` | Of people using one hand, 67% tap with the right thumb and 33% with the left [5] | Moderate |
| Visible feedback | `LPressable`, under 100 ms | Button quality drops clearly when visual feedback slips from 100 to 150 ms [6] | Strong |
| Vibration on press | `LTheme.haptics` | Tactile feedback improves typing on a touchscreen [7] | Moderate |
| Icons always have labels | `LBar`, `LFan` | Icons without labels do much worse on first use [8] | Moderate |
| Navigation stays visible | `LBar` | On phones, hidden menus are used in 57% of cases, partly visible ones in 86% [9] | Moderate |
| Labels above fields | `LField` | Label and field are read in a single eye movement [10] | Moderate |
| Errors after submitting | `LField` | Messages that appear while filling in give the worst results, 77 and 90 participants [11] | Conflicting |
| Bar with stripes moving back | `LProgress` | Feels 11% shorter for the same duration [12] | Strong |
| Limits at 1 and 10 seconds | `LTiming.quiet`, `LTiming.long` | Past 1 second the flow of thought breaks, past 10 seconds attention is lost [13] | Moderate |
| Circular menu | `LFan` | On computers, targets are found faster and with fewer errors than in a linear menu [14] | Indirect |
| Undo instead of confirm | `LUndo` | People get used to accepting dialogs without reading, 80,000 users [15] | Indirect |
| A moment before confirming | `showLConfirm` | In security dialogs on computers, briefly holding people back made an informed decision two to three times more likely [22] | Indirect |
| Larger long-form text | `LType.reading`, 18 | On websites, comprehension is better at 18 and 26 points, 104 participants [16] | Indirect |
| Light theme by default | `LTheme.spice` | Dark text on a light background is easier to read, for younger and older people [17] | Strong |

Most papers were read as abstracts, not in full. Read the source before you rely
on a number.

## Weak or conflicting evidence

- **The thumb zone is not a law.** People change their grip often, and they prefer to look at and touch the middle of the screen [2, 18]. So the main content stays in the middle. Only the controls that usually sit in the top corners move down.
- **Feeling reachable is not the same as distance.** Across 62,156 ratings, the grip people chose often differed from what their thumb could reach [19]. Test on a real phone.
- **When to show errors.** Study [11] recommends waiting until the form is done. Another test with 22 people found that a message right after leaving a field also helps, and that messages while typing slow people down [20]. `LField` takes the middle way: quiet while filling in, visible after submitting, then updated while the person fixes it.
- **Skeleton screens are not a default.** A study comparing them with spinners found no significant difference [21].
- **`LFan` and `LUndo`** still need their own tests. Study [14] ran on computers in 1988, and study [15] did not compare undo with a dialog.
- **The 18 in `LType.reading`** is a design choice. Study [16] measured points on websites, so its numbers do not carry over to phones directly.

## Sources

1. Parhi, Karlson & Bederson (2006). [Target size study for one-handed thumb use on small touchscreen devices](https://doi.org/10.1145/1152215.1152260). MobileHCI.
2. Hoober (2017). [Design for Fingers, Touch, and People, Part 3](https://www.uxmatters.com/mt/archives/2017/07/design-for-fingers-touch-and-people-part-3.php). UXmatters.
3. Conradi, Busch & Alexander (2015). [Optimal Touch Button Size for the Use of Mobile Devices while Walking](https://doi.org/10.1016/j.promfg.2015.07.182). Procedia Manufacturing.
4. Buschek, Hackenschmied & Alt (2017). [Dynamic UI Adaptations for One-Handed Use of Large Mobile Touchscreen Devices](https://doi.org/10.1007/978-3-319-67687-6_13). INTERACT.
5. Hoober (2013). [How Do Users Really Hold Mobile Devices?](https://www.uxmatters.com/mt/archives/2013/02/how-do-users-really-hold-mobile-devices.php) UXmatters. 1,333 observations.
6. Kaaresoja, Brewster & Lantz (2014). [Towards the Temporally Perfect Virtual Button](https://doi.org/10.1145/2611387). ACM Transactions on Applied Perception.
7. Hoggan, Brewster & Johnston (2008). [Investigating the Effectiveness of Tactile Feedback for Mobile Touchscreens](https://doi.org/10.1145/1357054.1357300). CHI.
8. Wiedenbeck (1999). [The Use of Icons and Labels in an End User Application Program](https://doi.org/10.1080/014492999119129). Behaviour & Information Technology.
9. Pernice & Budiu (2016). [Hamburger Menus and Hidden Navigation Hurt UX Metrics](https://www.nngroup.com/articles/hamburger-menus/). Nielsen Norman Group. 179 participants.
10. Penzo (2006). [Label Placement in Forms](https://www.uxmatters.com/mt/archives/2006/07/label-placement-in-forms.php). UXmatters.
11. Bargas-Avila, Oberholzer, Schmutz & de Vito (2007). [Usable Error Message Presentation in the World Wide Web](https://doi.org/10.1016/j.intcom.2007.01.003). Interacting with Computers.
12. Harrison, Yeo & Hudson (2010). [Faster Progress Bars](https://doi.org/10.1145/1753326.1753556). CHI.
13. Nielsen (1993). [Response Times: The 3 Important Limits](https://www.nngroup.com/articles/response-times-3-important-limits/). Nielsen Norman Group.
14. Callahan, Hopkins, Weiser & Shneiderman (1988). [An Empirical Comparison of Pie vs. Linear Menus](https://doi.org/10.1145/57167.57182). CHI.
15. Böhme & Köpsell (2010). [Trained to Accept? A Field Experiment on Consent Dialogs](https://doi.org/10.1145/1753326.1753689). CHI.
16. Rello, Pielot & Marcos (2016). [Make It Big! The Effect of Font Size and Line Spacing on Online Readability](https://doi.org/10.1145/2858036.2858204). CHI.
17. Piepenbrock, Mayr, Mund & Buchner (2013). [Positive Display Polarity Is Advantageous for Both Younger and Older Adults](https://doi.org/10.1080/00140139.2013.790485). Ergonomics.
18. Hoober (2017). [Design for Fingers, Touch, and People, Part 1](https://www.uxmatters.com/mt/archives/2017/03/design-for-fingers-touch-and-people-part-1.php). UXmatters.
19. Lee, Yau & Hui (2024). [Perceived User Reachability in Mobile UIs Using Data Analytics and Machine Learning](https://doi.org/10.1080/10447318.2024.2327199). International Journal of Human-Computer Interaction.
20. Wroblewski (2009). [Inline Validation in Web Forms](https://alistapart.com/article/inline-validation-in-web-forms/). A List Apart.
21. Mejtoft, Långström & Söderström (2018). [The Effect of Skeleton Screens](https://doi.org/10.1145/3232078.3232086). ECCE.
22. Bravo-Lillo, Komanduri, Cranor & Reeder (2013). [Your Attention Please: Designing Security-Decision UIs to Make Genuine Risks Harder to Ignore](https://doi.org/10.1145/2501604.2501610). SOUPS.
23. Bergström-Lehtovirta & Oulasvirta (2014). [Modeling the Functional Area of the Thumb on Mobile Touchscreen Surfaces](https://doi.org/10.1145/2556288.2557354). CHI. A measured model of what `LAudit` only sketches.
