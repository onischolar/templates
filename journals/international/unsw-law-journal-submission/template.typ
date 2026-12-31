#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults.with(quote-inset:1cm)
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ])
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","review-copy","supplement")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:3.17cm,right:3.17cm,top:2.54cm,bottom:2.54cm),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,region:"AU",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:13.8pt,justify:true)
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(leading:1.65pt,spacing:12.65pt,first-line-indent:0pt)
  show quote.where(block:true):set block(above:13.8pt,below:13.8pt)
  set heading(numbering:(..n)=>{let a=n.pos();if a.len()<=5{numbering(("I","A","1","(a)","(i)").at(a.len()-1),a.last())}else{none}})
  show heading:set block(width:100%,above:13.8pt,below:13.8pt,sticky:true)
  show heading:set text(size:12pt,weight:"regular",style:"normal")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):it=>align(center,upper(strong(it)))
  show heading.where(level:2):it=>align(center,strong(it))
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  show list:set list(indent:1cm,body-indent:0.4em,spacing:0pt)
  show enum:set enum(indent:1cm,body-indent:0.4em,spacing:0pt)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:("Arial Narrow",)+latin-sans,size:10pt,weight:"regular")
  show figure.where(kind:table):it=>{show figure.caption:set text(weight:"bold");it}
  show figure.caption:set par(leading:1.5pt,spacing:0pt,justify:false)
  show figure.caption:set align(left)
  show table:set text(font:("Arial Narrow",)+latin-sans,size:9pt)
  show table.cell:set par(leading:1.35pt,spacing:0pt,justify:false)
  set table(align:left+top,inset:4pt)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:1.5pt,spacing:0pt,justify:false,hanging-indent:1cm)
  set footnote.entry(indent:0pt,gap:0pt)
  show footnote.entry:it=>{show quote.where(block:true):set text(size:9pt);show quote.where(block:true):set block(inset:(left:1cm,right:1cm));it}
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:27.6pt,sticky:true,align(center,upper(strong(meta.title))))}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let person-note(a,i)={
    let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
    let details=(units.join("; "),)+("department","location","address","phone","email","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
    if details.filter(has).len()>0 or (i==0 and ("contact-details","author-note","acknowledgements","funding","conflicts","author-contributions","biography","ai-declaration","ai-disclosure").any(present)){
      footnote(numbering:n=>"*"*(i+1))[
        #details.filter(has).join("; ")
        #if i==0{for (label,k) in (("Contact details","contact-details"),("Author note","author-note"),("Acknowledgements","acknowledgements"),("Funding","funding"),("Competing interests","conflicts"),("Contributions","author-contributions"),("Biography","biography"),("AI declaration","ai-declaration"),("AI disclosure","ai-disclosure")){if present(k){[ #label: #s(k)]}}}
      ]
    }
  }
  let front()={
    title()
    if named and authors.len()>0{
      block(width:100%,below:27.6pt,align(center,text(size:10pt,authors.enumerate().map(((i,a))=>[#upper(a.name)#person-note(a,i)]).join(", "))))
      counter(footnote).update(0)
    }
    if present("abstract"){
      block(inset:(left:1cm,right:1cm),below:13.8pt)[
        #set text(size:11pt,style:"italic")
        #set par(leading:1.65pt,spacing:12.65pt,justify:true)
        #s("abstract")
      ]
    }
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let public()={
    section("Ethics statement",if named{"ethics"}else{"ethics-blind"})
    section("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    section("Data access restrictions",if named{"data-restriction"}else{"data-restriction-blind"})
  }
  let manual()=if present("bib_manual"){heading(numbering:none)[Author-supplied references];s("bib_manual")}
  let appendix()=if present("appendix"){ context {
    let save-h=counter(heading).get()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      h
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A1",counter(heading).get().first(),n))
    s("appendix")
    counter(heading).update(save-h)
  }}
  if mode=="title"{front()}
  else if mode=="supplement"{title();section("Supplementary material","supplement")}
  else{
    front()
    s("body")
    s("tables")
    s("figures")
    if present("notes"){block(s("notes"))}
    public()
    manual()
    appendix()
    if mode=="review-copy"{section("Supplementary material","supplement")}
    else if present("supplement"){block(text(style:"italic",[Supplementary material is retained in a separate file.]))}
  }
}
