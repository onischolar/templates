#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let yrs=meta.at("scheme",default:"crs")=="yrs"
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(x:25mm,top:91pt,bottom:25mm),foreground:pdf.artifact([
    #place(top+left,dx:25mm,dy:if yrs {25.5pt}else{42.2pt},
      text(font:latin-serif,size:9.5pt,top-edge:9.5pt,bottom-edge:0pt,if yrs {"YRS 1 (Nov 26)"}else{"CRS 1 (Nov 26)"}))
    #place(top+left,dx:298pt,dy:787.4pt,context text(font:latin-serif,size:9.5pt,top-edge:9.5pt,bottom-edge:0pt,str(counter(page).get().first()+(if yrs {3}else{2}))))
  ]))
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(spacing:1.8pt,leading:1.8pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:4pt,below:4pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line=text.size+par.leading
    if it.placement==none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  let line(c,above:0pt)=block(width:100%,above:above,below:1.8pt,sticky:true,c)
  let row(no,c,above:15.6pt)=line([
    #place(top+left,[#no])
    #pad(left:35.4pt,c)
  ],above:above)
  let prose(c)={
    set par(first-line-indent:(amount:18pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt)
    show table:set par(first-line-indent:0pt)
    c
  }
  let blockslot(k)=if k in slots {pad(left:35.4pt,if k in ("impact","background","research-plan"){prose(slots.at(k))}else{slots.at(k)})}
  line(text(weight:"bold")[PART II#h(13pt)DETAILS OF THE RESEARCH PROPOSAL])
  line(pad(left:56.6pt)[[To be completed by the applicant(s)]])
  row(text(weight:"bold","1."),text(weight:"bold","Objectives and Impact"),above:29.4pt)
  line(pad(left:35.4pt,emph[(a maximum of 800 words in total for the objectives and impact)]))
  row("(a)","Project objectives")
  line(pad(left:34pt)[[Please list the objectives in point form below]])
  v(13.8pt)
  for i in range(1,4) {
    let k="objective-"+str(i)
    block(width:100%,above:0pt,below:1.8pt,pad(left:40.8pt,[
      #place(top+left)[#(str(i)+".")]
      #pad(left:15.3pt,if k in slots {slots.at(k)}else{box(height:12pt)})
    ]))
  }
  row("(b)","Long-term impact")
  blockslot("impact")
  row(text(weight:"bold","2."),text(weight:"bold","Background of Research, Research Plan and Methodology"),above:29.4pt)
  line(pad(left:35.4pt,emph[(a maximum of ten A4 pages in total in standard RGC format for items (a) and (b))]))
  row("(a)","Background of research")
  blockslot("background")
  row("(b)","Research plan and methodology")
  if "body" in slots {pad(left:35.4pt,prose(slots.body))}
  blockslot("research-plan")
  row("(c)","A one-page Gantt chart showing the research activities")
  blockslot("gantt")
  row("(d)","A maximum of two additional non-text A4 pages of attached diagrams, photos, charts and tables etc., if any.")
  blockslot("figures")
  row("(e)","References")
  line(pad(left:35.4pt,emph[(a maximum of three A4 pages in standard RGC format for references is allowed for listing the publications cited in Sections 1 and 2. All references should be provided in full and include all authors.)]))
  blockslot("references")
  if "bibliography" in slots {pad(left:35.4pt,render-bib(slots.bibliography))}
  row("(f)","Output dissemination plan")
  v(13.8pt)
  if "dissemination" in slots {blockslot("dissemination")}
  else {
    pad(left:35.4pt, table(
      columns:(92.1pt,127.6pt,1fr),
      inset:(x:4pt,top:0pt,bottom:6pt),align:center+horizon,stroke:.7pt,
      rows:(auto,14.6pt,14.6pt),
      table.header(
        [Target timing of#linebreak()dissemination],
        [Type (Journal /#linebreak()Conference / Others)],
        [Name of journal, conference or#linebreak()other dissemination means],
      ),
      [],[],[],[],[],[],
    ))
  }
}
