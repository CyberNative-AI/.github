# 2,251 entries to check: the drug number and the ingredient don't match

`din-mismatches.csv` lists entries in the [Opus 5.5 doctor-patient dataset](https://huggingface.co/datasets/nisten/opus5-5-doctor-patient-conversations-all-human-diseases) whose Canadian drug number (DIN) belongs to a product without the stated ingredient. The 2,251 entries carry 1,079 different numbers. The entry for Votrient (pazopanib), for example, has the DIN of a children's ibuprofen product.

The dataset's maintainer [asked for this list](https://huggingface.co/datasets/nisten/opus5-5-doctor-patient-conversations-all-human-diseases/discussions/1). Each line is a flag to review, not a correction.

## Columns

| Column | Meaning |
|---|---|
| `row` | line in `opus5-5diseaseconversations.jsonl`, counted from 0 |
| `k` | position in that line's `related_drugs`, counted from 0 |
| `disease`, `brand`, `din`, `stated_ingredient` | copied from the dataset |
| `dpd_ingredients` | Health Canada's ingredient names for that DIN, as written in the 10 October download, joined with ` + ` |

Rows match dataset revision `9277244e`. Read `din` as text, or the leading zeros disappear.

## Find the entries

    import csv, json

    with open("din-mismatches.csv", encoding="utf-8", newline="") as f:
        wrong = {(int(r["row"]), int(r["k"])): r for r in csv.DictReader(f)}

    with open("opus5-5diseaseconversations.jsonl", encoding="utf-8") as f:
        for row, line in enumerate(f):
            for k, drug in enumerate(json.loads(line).get("related_drugs") or []):
                r = wrong.get((row, k))
                if r and (drug.get("din") or "").strip() == r["din"]:
                    print(row, k, r["din"], r["stated_ingredient"], "->", r["dpd_ingredients"])

In a separate check on our October copy of revision `9277244e`, it printed 2,251 lines. If you get fewer, that alone doesn't show the dataset has changed. Check that you have that revision, that the CSV is complete (2,251 lines plus the header), and that no lines in the dataset file were removed or reordered.

## What the list doesn't give you

- **The right DIN, or a training label.** A flag says that the product behind the DIN lacks the stated ingredient. It doesn't prove which field is wrong, and it doesn't give you the right DIN. Review an entry before you use it as a rejected or chosen example.
- **A pass for the other entries.** We compared ingredient names only, not brand, strength or form. Some unlisted entries that say Amoxil, for example, have the DIN of APO-AMOXI.
- **Numbers we didn't find.** In the 10 October download, another 1,219 entries have a number with no match: 1,108 eight-digit numbers, 109 written as `00000000`, and two that aren't eight digits (`AUTOLOGOUS` and `65597`). They aren't in this file.
- **The conversations.** We checked the `related_drugs` field only.
- **Medical advice.** This compares identifiers. It says nothing about treatment.

## How we checked

We looked up every DIN in Health Canada's Drug Product Database, downloaded on 10 October 2026, including products no longer sold. An entry is listed when none of the product's active ingredients matches the stated one by name, ignoring most salt words. Of the 2,853 entries whose DIN was in that download, 2,251 (79%) don't match.

**Correction to our first post:** we reported 2,254. Three of those had the right number: Humulin R, Humulin N and Tapazole. Health Canada uses another name for the same drug. A second check of every distinct pair of names found no others.

To check a line yourself, put its DIN at the end of this address: `https://health-products.canada.ca/api/drug/drugproduct/?lang=en&type=json&din=`

That gives the product's name and `drug_code`. To see the ingredients, put the code at the end of this address: `https://health-products.canada.ca/api/drug/activeingredient/?lang=en&type=json&id=`

## Sources and licences

- **Dataset fields:** published by nisten under [Apache 2.0](https://www.apache.org/licenses/LICENSE-2.0), with no separate LICENSE or NOTICE file at that revision. `din-mismatches.csv` takes the position, disease, brand, DIN and ingredient of the flagged entries from it and adds Health Canada's ingredient names. The licence text is below.
- **Ingredient names:** Contains information licensed under the [Open Government Licence – Canada](https://open.canada.ca/en/open-government-licence-canada). Health Canada has not endorsed this list.
- **Our selection and comparison:** also under Apache 2.0.

<details>
<summary>Apache License 2.0, full text</summary>

```text

                                 Apache License
                           Version 2.0, January 2004
                        http://www.apache.org/licenses/

   TERMS AND CONDITIONS FOR USE, REPRODUCTION, AND DISTRIBUTION

   1. Definitions.

      "License" shall mean the terms and conditions for use, reproduction,
      and distribution as defined by Sections 1 through 9 of this document.

      "Licensor" shall mean the copyright owner or entity authorized by
      the copyright owner that is granting the License.

      "Legal Entity" shall mean the union of the acting entity and all
      other entities that control, are controlled by, or are under common
      control with that entity. For the purposes of this definition,
      "control" means (i) the power, direct or indirect, to cause the
      direction or management of such entity, whether by contract or
      otherwise, or (ii) ownership of fifty percent (50%) or more of the
      outstanding shares, or (iii) beneficial ownership of such entity.

      "You" (or "Your") shall mean an individual or Legal Entity
      exercising permissions granted by this License.

      "Source" form shall mean the preferred form for making modifications,
      including but not limited to software source code, documentation
      source, and configuration files.

      "Object" form shall mean any form resulting from mechanical
      transformation or translation of a Source form, including but
      not limited to compiled object code, generated documentation,
      and conversions to other media types.

      "Work" shall mean the work of authorship, whether in Source or
      Object form, made available under the License, as indicated by a
      copyright notice that is included in or attached to the work
      (an example is provided in the Appendix below).

      "Derivative Works" shall mean any work, whether in Source or Object
      form, that is based on (or derived from) the Work and for which the
      editorial revisions, annotations, elaborations, or other modifications
      represent, as a whole, an original work of authorship. For the purposes
      of this License, Derivative Works shall not include works that remain
      separable from, or merely link (or bind by name) to the interfaces of,
      the Work and Derivative Works thereof.

      "Contribution" shall mean any work of authorship, including
      the original version of the Work and any modifications or additions
      to that Work or Derivative Works thereof, that is intentionally
      submitted to Licensor for inclusion in the Work by the copyright owner
      or by an individual or Legal Entity authorized to submit on behalf of
      the copyright owner. For the purposes of this definition, "submitted"
      means any form of electronic, verbal, or written communication sent
      to the Licensor or its representatives, including but not limited to
      communication on electronic mailing lists, source code control systems,
      and issue tracking systems that are managed by, or on behalf of, the
      Licensor for the purpose of discussing and improving the Work, but
      excluding communication that is conspicuously marked or otherwise
      designated in writing by the copyright owner as "Not a Contribution."

      "Contributor" shall mean Licensor and any individual or Legal Entity
      on behalf of whom a Contribution has been received by Licensor and
      subsequently incorporated within the Work.

   2. Grant of Copyright License. Subject to the terms and conditions of
      this License, each Contributor hereby grants to You a perpetual,
      worldwide, non-exclusive, no-charge, royalty-free, irrevocable
      copyright license to reproduce, prepare Derivative Works of,
      publicly display, publicly perform, sublicense, and distribute the
      Work and such Derivative Works in Source or Object form.

   3. Grant of Patent License. Subject to the terms and conditions of
      this License, each Contributor hereby grants to You a perpetual,
      worldwide, non-exclusive, no-charge, royalty-free, irrevocable
      (except as stated in this section) patent license to make, have made,
      use, offer to sell, sell, import, and otherwise transfer the Work,
      where such license applies only to those patent claims licensable
      by such Contributor that are necessarily infringed by their
      Contribution(s) alone or by combination of their Contribution(s)
      with the Work to which such Contribution(s) was submitted. If You
      institute patent litigation against any entity (including a
      cross-claim or counterclaim in a lawsuit) alleging that the Work
      or a Contribution incorporated within the Work constitutes direct
      or contributory patent infringement, then any patent licenses
      granted to You under this License for that Work shall terminate
      as of the date such litigation is filed.

   4. Redistribution. You may reproduce and distribute copies of the
      Work or Derivative Works thereof in any medium, with or without
      modifications, and in Source or Object form, provided that You
      meet the following conditions:

      (a) You must give any other recipients of the Work or
          Derivative Works a copy of this License; and

      (b) You must cause any modified files to carry prominent notices
          stating that You changed the files; and

      (c) You must retain, in the Source form of any Derivative Works
          that You distribute, all copyright, patent, trademark, and
          attribution notices from the Source form of the Work,
          excluding those notices that do not pertain to any part of
          the Derivative Works; and

      (d) If the Work includes a "NOTICE" text file as part of its
          distribution, then any Derivative Works that You distribute must
          include a readable copy of the attribution notices contained
          within such NOTICE file, excluding those notices that do not
          pertain to any part of the Derivative Works, in at least one
          of the following places: within a NOTICE text file distributed
          as part of the Derivative Works; within the Source form or
          documentation, if provided along with the Derivative Works; or,
          within a display generated by the Derivative Works, if and
          wherever such third-party notices normally appear. The contents
          of the NOTICE file are for informational purposes only and
          do not modify the License. You may add Your own attribution
          notices within Derivative Works that You distribute, alongside
          or as an addendum to the NOTICE text from the Work, provided
          that such additional attribution notices cannot be construed
          as modifying the License.

      You may add Your own copyright statement to Your modifications and
      may provide additional or different license terms and conditions
      for use, reproduction, or distribution of Your modifications, or
      for any such Derivative Works as a whole, provided Your use,
      reproduction, and distribution of the Work otherwise complies with
      the conditions stated in this License.

   5. Submission of Contributions. Unless You explicitly state otherwise,
      any Contribution intentionally submitted for inclusion in the Work
      by You to the Licensor shall be under the terms and conditions of
      this License, without any additional terms or conditions.
      Notwithstanding the above, nothing herein shall supersede or modify
      the terms of any separate license agreement you may have executed
      with Licensor regarding such Contributions.

   6. Trademarks. This License does not grant permission to use the trade
      names, trademarks, service marks, or product names of the Licensor,
      except as required for reasonable and customary use in describing the
      origin of the Work and reproducing the content of the NOTICE file.

   7. Disclaimer of Warranty. Unless required by applicable law or
      agreed to in writing, Licensor provides the Work (and each
      Contributor provides its Contributions) on an "AS IS" BASIS,
      WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or
      implied, including, without limitation, any warranties or conditions
      of TITLE, NON-INFRINGEMENT, MERCHANTABILITY, or FITNESS FOR A
      PARTICULAR PURPOSE. You are solely responsible for determining the
      appropriateness of using or redistributing the Work and assume any
      risks associated with Your exercise of permissions under this License.

   8. Limitation of Liability. In no event and under no legal theory,
      whether in tort (including negligence), contract, or otherwise,
      unless required by applicable law (such as deliberate and grossly
      negligent acts) or agreed to in writing, shall any Contributor be
      liable to You for damages, including any direct, indirect, special,
      incidental, or consequential damages of any character arising as a
      result of this License or out of the use or inability to use the
      Work (including but not limited to damages for loss of goodwill,
      work stoppage, computer failure or malfunction, or any and all
      other commercial damages or losses), even if such Contributor
      has been advised of the possibility of such damages.

   9. Accepting Warranty or Additional Liability. While redistributing
      the Work or Derivative Works thereof, You may choose to offer,
      and charge a fee for, acceptance of support, warranty, indemnity,
      or other liability obligations and/or rights consistent with this
      License. However, in accepting such obligations, You may act only
      on Your own behalf and on Your sole responsibility, not on behalf
      of any other Contributor, and only if You agree to indemnify,
      defend, and hold each Contributor harmless for any liability
      incurred by, or claims asserted against, such Contributor by reason
      of your accepting any such warranty or additional liability.

   END OF TERMS AND CONDITIONS

   APPENDIX: How to apply the Apache License to your work.

      To apply the Apache License to your work, attach the following
      boilerplate notice, with the fields enclosed by brackets "[]"
      replaced with your own identifying information. (Don't include
      the brackets!)  The text should be enclosed in the appropriate
      comment syntax for the file format. We also recommend that a
      file or class name and description of purpose be included on the
      same "printed page" as the copyright notice for easier
      identification within third-party archives.

   Copyright [yyyy] [name of copyright owner]

   Licensed under the Apache License, Version 2.0 (the "License");
   you may not use this file except in compliance with the License.
   You may obtain a copy of the License at

       http://www.apache.org/licenses/LICENSE-2.0

   Unless required by applicable law or agreed to in writing, software
   distributed under the License is distributed on an "AS IS" BASIS,
   WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   See the License for the specific language governing permissions and
   limitations under the License.
```

</details>
