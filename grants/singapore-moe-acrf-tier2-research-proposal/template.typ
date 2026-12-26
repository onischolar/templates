#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let ep3=get("discipline_panel",d:"EP1")=="EP3"
  let authors=if named{meta.authors}else{()}
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(end,[Continued]);v(4pt)})},repeat-caption:true)
  set document(title:if filled(meta.title){meta.title}else{"AcRF Tier 2 Research Proposal"},author:authors.map(a=>a.name))
  // The January 2024 official proposal sample is US Letter, with measured 0.7in side margins.
  set page(paper:"us-letter",margin:(top:36pt,bottom:36pt,left:50.4pt,right:50.4pt),numbering:none)
  set text(font:latin-sans,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:13.8pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:13.8pt,below:1.8pt,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set figure(gap:7pt)
  set table(align:left+top,inset:(x:5pt,top:4pt,bottom:7pt))
  let top-title(x)=heading(level:1,outlined:false,numbering:none,x)
  let sub-title(x)=heading(level:2,outlined:false,numbering:none,x)
  let put(k)=if filled(s(k)){s(k)}
  if filled(meta.title){align(center,strong(meta.title))}
  top-title([A. PROJECT SUMMARY])
  put("abstract")
  put("resubmission")
  top-title([B. PROJECT DESCRIPTION])
  sub-title([i. SIGNIFICANCE OF RESEARCH / INTRODUCTION])
  put("significance")
  put("body")
  // EP3 explicitly requires preliminary studies before the approach.
  if ep3 and filled(s("preliminary-studies")){
    sub-title([PRELIMINARY STUDIES])
    put("preliminary-studies")
  }
  sub-title([ii. SCIENTIFIC AND TECHNICAL APPROACH])
  put("approach")
  if not ep3{put("preliminary-studies")}
  put("data-management")
  put("ethics-approval")
  sub-title([iii. INVESTIGATORS])
  if authors.len()>0{
    for a in authors{
      strong(a.name)
      if filled(a.at("affiliation",default:"")){[ — #a.affiliation]}
      parbreak()
    }
  }
  if named{put("investigator-roles")}
  sub-title([iv. ENVIRONMENT])
  put("environment")
  put("acknowledgements")
  if filled(s("progress-report")){top-title([PROGRESS REPORT]);put("progress-report")}
  if filled(s("appendix")){top-title([APPENDIX]);put("appendix")}
  if filled(s("bibliography")){top-title([REFERENCES]);render-bib(s("bibliography"))}
  if filled(s("research-achievements")){top-title([NARRATIVE OF RESEARCH ACHIEVEMENTS]);put("research-achievements")}
  if named and filled(s("supplementary-information")){
    top-title([SUPPLEMENTARY INFORMATION OF THE APPLICANT(S)])
    put("supplementary-information")
  }
  pagebreak(weak:true)
  {
    show heading: set block(below:6pt)
    top-title([A. Proposed Targets])
  }
  // Official 2026 Annex C fixed list: blank until the applicant supplies actual targets.
  {
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    table(
      columns:(3fr,1fr),
      stroke:.5pt,
      align:(left+top,left+top),
      inset:(x:5pt,top:3pt,bottom:5pt),
      table.cell(colspan:2)[*a. Manpower training*],
      [No. of Masters students to be trained],get("target_masters"),
      [No. of PhD students to be trained],get("target_phd"),
      [No. of Undergraduate students to be trained],get("target_undergraduate"),
      table.cell(colspan:2)[*b. Research targets*],
      [No. of Publications],get("target_publications"),
      [No. of Publications in top 10% Journals],get("target_top_journals"),
      [No. of Conference Presentations],get("target_conferences"),
      [No. of Technology Disclosures (if applicable)],get("target_disclosures"),
      [No. of patents (if applicable)],get("target_patents"),
      [No. of software tools (if applicable)],get("target_software"),
      [Others (please describe):],get("target_other"),
    )
  }
  {
    show heading: set block(below:6pt)
    top-title([B. Research Milestones])
  }
  if filled(s("milestones")){
    show table.cell: set table.cell(stroke:.5pt)
    put("milestones")
  }else{
    table(
      columns:(.7fr,3fr,1fr,1fr),
      stroke:.5pt,
      inset:(x:5pt,top:4pt,bottom:5pt),
      align:(center+top,left+top,center+top,center+top),
      table.header([*S/N*],[*Milestone*],[*Start Month*],[*Duration*]),
      ..range(1,4).map(i=>{
        let milestone=get("milestone_"+str(i))
        (if filled(milestone){str(i)}else{[]},milestone,get("milestone_start_"+str(i)),get("milestone_duration_"+str(i)))
      }).flatten(),
    )
  }
}
