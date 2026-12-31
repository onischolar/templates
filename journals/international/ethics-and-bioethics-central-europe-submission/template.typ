#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:1.25cm,right:1.25cm))
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=meta.at("document_part",default:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let lead=1.8pt
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5cm,all:false),leading:lead,spacing:lead,justify:true)
  set heading(numbering:none)
  show heading:h=>block(width:100%,sticky:true,above:15.6pt,below:lead,{
    set par(first-line-indent:0pt,justify:false)
    align(if h.level==1 and h.body!=[References]{center}else{left},text(size:12pt,weight:"bold",h.body))
  })
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt)
  show quote.where(block:true):set block(above:lead,below:lead)
  set footnote(numbering:"1")
  set footnote.entry(gap:1.5pt,indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(k,label)=if present(k){heading(level:1,numbering:none,label);s(k);parbreak()}
  let pair(k,label)=if has(safe(k)){heading(level:1,numbering:none,label);safe(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:10pt,sticky:true,align(center,strong(meta.title)))}
  let author-note(a)={
    let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let fields=units+(a.at("address",default:""),a.at("email",default:""),if has(a.at("orcid",default:"")){[ORCID: #a.orcid]}else{none},a.at("present_address",default:""),a.at("note",default:"")).filter(has)
    if fields.len()>0{fields.join("; ")}
  }
  let identity()=if named{
    if people.len()>0{block(width:100%,below:10pt,align(center,people.map(a=>[#strong(a.name)#if has(author-note(a)){footnote(author-note(a))}]).join(", ")))}
    let address=meta.at("correspondence_address",default:"")
    let info=(address,s("correspondence")).filter(has)
    if info.len()>0{block(width:100%,align(center,[Correspondence#footnote(info.join(parbreak()))]))}
  }
  let front()={title();identity();{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    if present("abstract"){block(strong[Abstract]);s("abstract")}
    if meta.keywords_list.len()>0{block(above:10pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  }}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)}else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      block(width:100%,sticky:true,text(weight:"bold",[Appendix #counter(heading).display("A"). #h.body]))
    }
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.depth==1){heading[Appendix]}
    {show strong:v=>emph(v.body);c}
  }
  if mode=="title"{front();if named{section("author-note",[Author note]);section("acknowledgements",[Acknowledgements]);section("funding",[Funding])};return}
  if mode=="cover"{title();identity();if named{s("cover-letter")};return}
  if mode=="supplement"{heading(numbering:none)[Supplementary material];s("supplement");return}
  front()
  {show strong:v=>emph(v.body);s("body");s("figures");s("tables")}
  if named{section("author-note",[Author note]);section("acknowledgements",[Acknowledgements]);section("funding",[Funding]);section("author-contributions",[Author contributions])}
  pair("competing-interests",[Competing interests]);pair("ethics",[Ethics]);pair("data-availability",[Data availability]);pair("ai-declaration",[AI disclosure])
  section("abbreviations",[Abbreviations])
  if present("notes"){block([Additional note#footnote(s("notes"))])}
  appendix();refs()
  if mode=="complete"{section("supplement",[Supplementary material]);if named{section("cover-letter",[Cover letter])}}
  else{
    if present("supplement"){block([Supplementary material is supplied separately.])}
    if named and present("cover-letter"){block([The cover letter is supplied separately.])}
  }
}
