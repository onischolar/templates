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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(leading:1.65pt,spacing:12.65pt,first-line-indent:0pt)
  show quote.where(block:true):set block(above:13.8pt,below:13.8pt)
  set heading(numbering:(..n)=>{let a=n.pos();if a.len()>1 and a.len()<=4{numbering(("1","(a)","(i)").at(a.len()-2),a.last())}else{none}})
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):it=>align(center,upper(it))
  show heading.where(level:2):set text(style:"italic")
  show list:set list(indent:1cm,body-indent:0.4em,spacing:0pt)
  show enum:set enum(indent:1cm,body-indent:0.4em,spacing:0pt)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:latin-serif,size:11pt,weight:"regular")
  show figure.where(kind:table):it=>{show figure.caption:set text(weight:"bold");it}
  show figure.caption:set par(leading:1.5pt,spacing:0pt,justify:false)
  show figure.caption:set align(left)
  show table:set text(font:latin-serif,size:11pt)
  show table.cell:set par(leading:1.35pt,spacing:0pt,justify:false)
  set table(align:left+top,inset:4pt)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:3.8pt,spacing:3.8pt,justify:false)
  set footnote.entry(indent:0pt,gap:4pt)
  show footnote.entry:it=>{show quote.where(block:true):set text(size:9pt);show quote.where(block:true):set block(inset:(left:1cm,right:1cm));it}
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let identity()=if named and authors.len()>0{
    let private=("contact-details","author-note","acknowledgements","funding","conflicts","author-contributions","biography","ai-declaration","ai-disclosure")
    align(center)[#smallcaps(authors.map(a=>a.name).join(" and "))#if private.any(present) or authors.len()>0{
      footnote(numbering:n=>"*")[
        #for a in authors{
          let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
          let addr=(a.at("department",default:""),units.join("; "),a.at("address",default:""),a.at("location",default:"")).filter(has)
          if addr.len()>0{emph(addr.join(", "));linebreak()}
          if has(a.at("email",default:"")){emph(a.email);linebreak()}
          let contacts=("phone","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
          if contacts.len()>0{contacts.join("; ");linebreak()}
        }
        #for (label,k) in (("Contact details","contact-details"),("Author note","author-note"),("Acknowledgements","acknowledgements"),("Funding","funding"),("Competing interests","conflicts"),("Contributions","author-contributions"),("Biography","biography"),("AI declaration","ai-declaration"),("AI disclosure","ai-disclosure")){if present(k){[#label: #s(k) #linebreak()]}}
      ]
    }#parbreak()]
    counter(footnote).update(0)
  }
  let front()={
    title()
    identity()
    if present("abstract"){
      block(inset:(left:.5in),below:15.6pt)[
        #set text(size:12pt,style:"italic")
        #set par(leading:15.6pt,spacing:15.6pt,justify:false)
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
