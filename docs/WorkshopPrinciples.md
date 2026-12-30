# Workshop design principles

## Customer diagnostics

Teach the player where a component lives, what blocks access, and how to test it. Keep the diagnosis in the player's hands. In Apprentice, offer a location or a tool technique when it becomes useful. Let players compare visible wear, movement or instrument readings, choose which parts to order, and verify the repair. Avoid highlighting the failed part or forcing a checklist.

Match the depth of a repair to the problem. Some jobs reward comparing symptoms or testing a suspect part. Others are satisfying because the fault is obvious and the fix takes a minute. Keep routine work quick. Add a step only when it gives the player useful information, a meaningful decision or a satisfying physical action.

## Gameplay review

Ask twice, once before building and again after playing. **What makes this enjoyable on the first try, and what keeps it worth doing on the fifth?**

- Identify what the player gets to notice, decide, practice or create. A satisfying mechanical action can stand on its own. Keep routine actions quick.
- Try following prompts blindly. If that solves the whole job, look for a clue the player could interpret, a tool they could use or a result they could verify. Apprentice help should teach them how to reason through the next job.
- Try a plausible mistake. Can the player recognize what happened, recover and tell when the problem is solved? Keep targets easy to find and feedback clear.
- Repeat the task. Cut steps that only add clicks, travel or waiting. Record what was enjoyable, where it dragged and what to change. Automated checks establish behavior. Record enjoyment as unverified until a person has tried it.

For example, two customers might both report a click when starting. One car has a weak battery and the other has a poor ground. Let the player compare readings, choose a repair and hear the starter turn the engine over. A correct diagnosis on the second car saves the cost of an unnecessary battery.

## Hands-on interaction

**If a player would reasonably expect to pick something up, move it, turn it or put it down, let them do it in the world.** Apply this to new features and revisions. Ask what the player should control directly and what they should see, hear or feel as a result.

- Use Shadetree's shared handling and fastener controls. Keep the same part recognizable through removal, storage and refitting. For a dented panel, aim to preserve its actual shape, finish and attached pieces in the player's hands.
- Let players position equipment themselves. Use alignment help and stable supports where needed. Rust Bucket's hoist was unreliable and its jack and stands were prone to glitches. Prototype lifting separately and verify that the load stays put while the player works before replacing existing equipment.
- Use Rust Bucket's floor jack and stands as the reference for player control. Let the player roll the jack in from any clear angle, pump it where it sits, place each stand independently and adjust its post. Let contact determine what lifts and which stands take weight. Avoid mandatory snap points, a fixed stand count and scripted setup sequences. Show load transfer through suspension travel and the car settling. Check for false slips when setting tools down, removing a wheel, rebuilding the vehicle and reloading a save.
- While carrying a stand, show one subtle mark on the floor under the player's aim, even under the car. Outline the base so the player can judge clearance. Use the displayed position for placement and clear the preview on release. The mark shows where the stand will land. The player judges whether the saddle lines up with a support point.
- Keep the current fluid interactions as the baseline. Improve them where feedback or control is lacking. Extra steps should earn their place in a playtest.

## Workshop layout and assembly

**Start with open floor space.** Keep the walk around the Barstow and the route to the stand clear. Give a new task a spot on an existing bench first. Add furniture only when a playtest shows a need for it. Tab already supplies hand tools.

**A player should be able to rebuild the engine by looking at the parts and how they fit together.** Inspection is optional help for finding something they missed. These principles apply to new work and revisions of existing assemblies.

## How parts should look and feel

1. **Show the hardware.** Give each interactive fastener a recognizable head, nut, clip or clamp at the actual attachment point. If another part hides it, removing that part should expose it. A player should be able to follow a hose to its fitting.
2. **Favor readable proportions.** Slightly enlarge small features when needed at normal working distance. Preserve believable clearances, tool sizes and mounting locations.
3. **Use material contrast.** Let zinc hardware stand out against dark iron. Give brass unions, rubber hoses and steel clamps distinct finishes. Check them under garage lighting with highlights off.
4. **Show what changed.** Bolts rise as they loosen, disconnected ends move clear and fitted parts settle into their seats. Keep the interaction target aligned with the moving part. Keep the selected tool visible in hand and give it a small movement on accepted turns. The tool model does not need to touch the fastener.
5. **Allow forgiving aim.** Favor nearby hardware that fits the selected tool. Keep the part body easy to grab and adjacent fittings individually selectable. A small hand movement should leave the player working on the intended fastener.
6. **Keep interactions consistent.** Use the same pickup, placement, tool selection and turning gestures across assemblies. Keep ordinary hardware captive where practical. Avoid extra trips to the bench for routine steps.

7. **Let the player choose the tool.** Starting with 0.11.0, the player selects the tool, size and any required torque setting. Aiming, interacting, inspecting and scrolling over hardware must never equip a tool or change its settings. A wrong fit leaves the hardware unchanged. Keep size changes available at the car and let the player use the same wrench across a row of matching bolts. Hand fasteners stay hand-operated.

## Playtest checklist

Start with inspection off and no location guide. Use the normal walking and leaning views. Choose a job that directly exercises the change. For a target or prompt, reproduce the player's last action, try one adjacent part and verify the result. For a stored state change, interrupt the job and reload. Skip irrelevant items below. The full 2V-to-4V swap is retired from routine playtests.

Use `python tests/check240.py --list` to choose relevant offline checks. Combine groups when behavior crosses a boundary, such as `wheels deliveries`. Use `--plan` to preview the selection. The default is three quick input, tool and focus checks. Reserve `--all` for broad changes or release candidates. Record the group and what was actually exercised. A check of historical results cannot validate a current build. Use BeamNG for the specific changed interaction, rendering or physics that offline checks cannot demonstrate.

- [ ] Before hovering, identify the visible fasteners and trace the connections by eye. Check that the named target is visible and reachable from a normal player position.
- [ ] Try the center and edges of each target. Check that the tool stays on the intended fastener through a turn and that the part can still be picked up by its body.
- [ ] Leave one fastener tight. Look for the difference by eye, then try lifting the part. Check that the feedback accurately counts what remains.
- [ ] Set the removed pieces down separately, retrieve them and reassemble. Confirm the affected system works. Check for a missed connection or an unintended change to a neighboring part.
- [ ] For movable equipment, try an off-center placement, reposition it and let go. For lifts, transfer the load, remove and refit a part, then lower the car. Check for sliding, bouncing or a sudden drop. Test save and reload at a supported stopping point.
- [ ] Repeat the missed-fastener check with inspection enabled. Verify the markers and counts agree with the physical state.
- [ ] Try an incorrect wrench size on the changed fastener. The tool should remain selected and the bolt should stay put. Select the correct size manually and try again. Verify hand operation or independent torque selection where applicable.

Record the viewpoint and a screenshot for anything found only by sweeping the cursor, reading a prompt or enabling inspection. Revisit the model, lighting or targeting as appropriate. Scripted tests can verify selection and mechanical state. Keep visual discovery open until a person has tried it without knowing the target coordinates.

## Shared parts and service

- Buy replacements through the normal parts store. Use the same paid order, freight, delivery pallet or physical store collection regardless of the eventual owner. Confirm the order once. A wrench, a diagnosis, removing a part and hovering over a work point must never place an order.
- Use the physical component as the source of identity, fitment, ownership, condition, damage and adjustments. Moving a part between hands, floor, shelf, station and compatible assemblies preserves that information. Check both sides of an exchange before changing either. Never use a matching part number alone to consume a customer part.
- Let players strip an assembly and compare components before committing money. Let them refit a serviceable original and use compatible stock. A failed part reinstalled should reproduce its symptoms. Wrong purchases remain ordinary inventory.
- Make location, fastener travel, contact, fit and access meaningful. Use the shared wrench controls, proper sockets and final torque where required. Keep visible hardware aligned with the live part at rest and on supports. Carry and place removed pieces freely. Preserve work when moving away, closing a menu or reloading.
- Customer authorization, ownership and billing live on the ticket. Mechanical behavior belongs to the assembly. Check condition, assembly and a meaningful verification result for payment. A hidden step counter or possession of a receipt cannot certify a repair. Avoid rewarding unrequested work.
- Give a symptom, a comparison and an independent test wherever practical. Apprentice can teach location and technique. Show what actually happens under a plausible mistake. Treat loss of starter engagement differently from a fault that makes driving inappropriate.
- Describe vehicle-specific geometry and compatibility in profiles. Share interaction, freight, tools, wear, and save behavior. Use the laptop or phone for transactions and paperwork. Leave handling and mechanical work in the shop.
- Test a wrong tool, a wrong part, a used part, a second compatible assembly, a mid-job reload and retry, low cash and cancelled work. Count the parts, balances and owners before and after. Write down any remaining exception and a test that would expose it.
