#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let student=g("journal_section",d:"article")=="student"
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover","cv","preemption")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()<=5{numbering(("I.","A.","1.","i.","a.").at(n.len()-1),n.last())}else{none}})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"normal")
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set footnote.entry(gap:5pt,clearance:12pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))}
  let section(l,k)=if present(k){heading(numbering:none,outlined:false,l);s(k);parbreak()}
  let identity()=if named{
    set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
    for a in authors{
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      block([#strong(a.name)#if units.len()>0{[, #units.join("; ")]}])
      let contact=(("Email","email"),("Phone","phone"),("Address","address"),("ORCID","orcid"),("Present address","present_address"),("Author note","note")).map(((label,k))=>{let v=a.at(k,default:"");if has(v){[#label: #v]}else{none}}).filter(has)
      if contact.len()>0{block(contact.join("; "))}
    }
    section("Contact details","contact-details")
  }
  let private()=if named{
    for (l,k) in (("Acknowledgments","acknowledgements"),("Funding","funding"),("Author contributions","author-contributions"),("Author note","author-note"),("Biography","biography")){section(l,k)}
  }
  let declarations()=for (l,k) in (("Competing interests","conflicts"),("Ethics / IRB approval","ethics"),("Data availability","data-availability"),("AI disclosure","ai-use")){section(l,if named{k}else{k+"-blind"})}
  let front()={section("Abstract","abstract");if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}}
  let appendix()=if present("appendix"){context{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c
  }}
  let wc()=if has(g("word_count")){block([Word count: #g("word_count")])}
  let preempt()=section("Preemption check",if named{"preemption-check"}else{"preemption-check-blind"})
  let cover()={
    section("Cover letter",if named{"cover-letter"}else{"cover-letter-blind"})
    preempt()
    section("Faculty consulted and comments",if named{"advisor-comments"}else{"advisor-comments-blind"})
    section("Sources relied upon",if named{"relied-on-sources"}else{"relied-on-sources-blind"})
    if mode=="cover"{section("Abstract and argument","abstract")}
    section("Expected completion date",if named{"expected-date"}else{"expected-date-blind"})
  }
  let main()={
    title();identity();wc();front()
    if present("body") and (g("table_of_contents",d:true)){outline(title:[Contents],indent:auto);parbreak()}
    counter(heading).update(0)
    s("body");s("tables");s("figures")
    section("Additional notes","notes")
    if present("bib_manual"){section("Author-supplied references","bib_manual")}
    declarations();private();appendix()
    if mode!="complete" and ("cover-letter","cover-letter-blind","preemption-check","preemption-check-blind","advisor-comments","advisor-comments-blind","relied-on-sources","relied-on-sources-blind","expected-date","expected-date-blind").any(present){block([Cover letter is supplied separately.])}
    if named and mode!="complete" and present("curriculum-vitae"){block([Curriculum vitae is supplied separately.])}
    if mode=="complete"{section("Supplementary material","supplement");s("supplementary");cover();if named{section("Curriculum vitae","curriculum-vitae")}}
    else if present("supplement") or present("supplementary"){block([Supplementary material is supplied separately.])}
  }
  if mode=="title"{title();identity();wc();private();declarations()}
  else if mode=="cover"{title();if named{identity()};cover()}
  else if mode=="cv"{title();identity();if named{section("Curriculum vitae","curriculum-vitae")}}
  else if mode=="supplement"{title();section("Supplementary material","supplement");s("supplementary")}
  else{main()}
}
