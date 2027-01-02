#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ])
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","cover","review-copy","supplement")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right,header:if has(g("short_title")){align(right,text(size:9pt,g("short_title")))}else{none})
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:18pt,all:false),leading:1.55pt,spacing:1.55pt,justify:true)
  set heading(numbering:(..n)=>{let a=n.pos();if a.len()<=3{numbering(("I.","A.","1.").at(a.len()-1),a.last())}else{none}})
  show heading:set block(width:100%,above:11.55pt,below:11.55pt,sticky:true)
  show heading:set text(size:10pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):it=>align(left,upper(it))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show image.where(alt:none):set image(alt:"Description not supplied.")
  set figure(gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:"algorithm"):set par(spacing:3pt)
  show raw.where(block:true):set block(above:4pt,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt,weight:"regular")
  show figure.caption:set par(leading:1.4pt,spacing:0pt,first-line-indent:0pt,justify:false)
  show figure.caption:set align(left)
  show table:set text(size:9pt)
  show table.cell:set par(leading:1.4pt,spacing:0pt,first-line-indent:0pt,justify:false)
  set table(align:left+top,inset:3pt)
  show footnote.entry:set text(size:8pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:1.24pt,spacing:0pt,first-line-indent:0pt,justify:true)
  set footnote.entry(gap:0pt)
  let image-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(image-alt).flatten()
  }
  show:oni-figures.with(layout:p=>{
    if p.above{p.captions;v(4pt);p.body}else{p.body;v(4pt);p.captions}
    if p.kind==image{
      let a=image-alt(p.body).filter(v=>has(v) and v!=number-text(p.title) and v!="Description not supplied.").dedup()
      block([#text(weight:"bold")[Alt text:] #if a.len()>0{a.join("; ")}else{[Alternative description is required for this illustration.]}])
    }
    if p.note!=none{block(text(size:8pt,p.note))}
    p.footnotes
  })
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:11.55pt,sticky:true,align(center,text(size:14pt,upper(meta.title))))}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let symbols=("*","†","‡","§")
  let person-note(a,i)={
    let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
    let details=(units.join("; "),)+("department","email","address","phone","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
    if details.filter(has).len()>0 or (i==0 and ("contact-details","author-note","conflicts","biography").any(present)){
      footnote(numbering:n=>symbols.at(calc.rem(i,4))*(calc.floor(i/4)+1))[
        #details.filter(has).join("; ")
        #if i==0{for (label,k) in (("Contact details","contact-details"),("Author note","author-note"),("Conflict of interest","conflicts"),("Biography","biography")){if present(k){[ #label: #s(k)]}}}
      ]
    }
  }
  let front()={
    title()
    if named and authors.len()>0{
      block(width:100%,below:23.1pt,align(center,text(size:11pt,style:"italic",authors.enumerate().map(((i,a))=>[#a.name#person-note(a,i)]).join(" & "))))
      counter(footnote).update(0)
    }
    if present("abstract") or has(g("jel_codes")){
      block(inset:(left:36pt,right:36pt),below:11.55pt)[
        #set par(leading:1.4pt,spacing:0pt,first-line-indent:0pt,justify:true)
        #if present("abstract"){block(sticky:true,text(size:10pt)[ABSTRACT]);text(size:9pt,s("abstract"));parbreak()}
        #if has(g("jel_codes")){v(10.4pt);text(size:9pt,[#emph[JEL:] #g("jel_codes")])}
      ]
    }
    if meta.keywords_list.len()>0{block(text(size:9pt,[Keywords: #meta.keywords_list.join(", ")]))}
    if has(g("word_count")){block(text(size:9pt,[Word count: #g("word_count")]))}
  }
  let public()={
    section("Ethics statement",if named{"ethics"}else{"ethics-blind"})
    section("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    section("Data access restrictions",if named{"data-restriction"}else{"data-restriction-blind"})
  }
  let appendix()=if present("appendix"){context{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);h}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c
  }}
  if mode=="title"{front()}
  else if mode=="cover"{if named{title();section("Cover letter","cover-letter");section("Response to reviewers","response-to-reviewers")}}
  else if mode=="supplement"{title();section("Supplementary material","supplement")}
  else{
    front();s("body");s("tables");s("figures");appendix()
    if named{section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author contributions","author-contributions");section("AI statement","ai-declaration");section("AI disclosure","ai-disclosure")}
    public()
    if present("notes"){block(s("notes"))}
    if present("bib_manual"){heading(numbering:none)[Author-supplied references];s("bib_manual")}
    if mode=="review-copy"{section("Supplementary material","supplement");if named{section("Cover letter","cover-letter");section("Response to reviewers","response-to-reviewers")}}
    else{if present("supplement"){block(text(style:"italic",[Supplementary material is supplied separately.]))};if named and present("cover-letter"){block(text(style:"italic",[Cover letter is supplied separately.]))}}
  }
}
