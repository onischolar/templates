#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("output_part",d:"manuscript")
  let count-only=mode=="word-count"
  let named=not meta.is_blind and not count-only
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1.5in,numbering:if mode in ("title","disclosure"){none}else{"1"},number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:(amount:10.1pt,all:true),justify:true)
  let outline-number(..n)={
    let seq=n.pos()
    if seq.len()==1{numbering("I.",seq.first())}
    else if seq.len()==2{numbering("A.",seq.last())}else{[]}
  }
  set heading(numbering:outline-number)
  show heading:h=>context{
    let n=counter(heading).at(h.location())
    set par(first-line-indent:0pt)
    let body=if h.numbering!=none and h.depth<=2{[#numbering(h.numbering,..n) #h.body]}else{h.body}
    if h.depth<=2{block(width:100%,above:14pt,below:12pt,sticky:true,align(center,if h.depth==2{emph(body)}else{strong(body)}))}
    else if h.depth==3{[#emph(h.body).— ]}else{[#strong(h.body): ]}
  }
  set math.equation(numbering:"(1)",number-align:left)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>context{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    let lab=if c.numbering==none{[]}else{smallcaps([#c.supplement #c.counter.display(c.numbering)])}
    block(width:100%,sticky:c.kind==table,align(center,text(size:9pt,[#lab#if lab!=[]{if c.kind==table{[—]}else{[. ]}}#smallcaps(c.body)])))
  }
  set table(stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}),inset:3pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:set text(size:10pt)
  show table: set footnote(numbering:"a")
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,above:0pt,below:8pt,sticky:true,align(center,text(size:14pt,t)))}
  let affiliations(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup().join("; ")
  let contacts()=authors.map(a=>[#a.name#if has(affiliations(a)){[: #affiliations(a)]}#if has(a.at("email",default:"")){[ (#a.email)]}]).join(parbreak())
  let author-note()=(contacts(),s("author-note"),s("acknowledgements"),s("funding"),s("ethics"),s("trial-registration"),s("author-contributions")).filter(has).join(parbreak())
  let byline()=if named and authors.len()>0{
    let n=author-note()
    align(center,[By #smallcaps(authors.map(a=>a.name).join(", ",last:if authors.len()==2{" and "}else{", and "}))#if has(n){footnote(n,numbering:"*");counter(footnote).update(0)}])
  }
  let abstract()=if has(s("abstract")){
    block(width:100%,inset:(x:0.3in),above:10pt,below:18pt,{
      set text(style:"italic")
      set par(first-line-indent:0pt)
      s("abstract")
    })
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:1.27cm)}else{s("bib_manual")}
  }
  let flow(c)=if has(c){
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    oni-run-in-headings(c,levels:(3,4,5,6))
  }
  let body()=if has(s("body")){
    let nodes=s("body").at("children",default:(s("body"),))
    let first=nodes.position(x=>x.func()==heading and x.depth==1)
    if first!=none and lower(nodes.at(first).body.at("text",default:""))=="introduction"{
      flow(nodes.slice(0,first).join())
      {set heading(numbering:none);show heading:_=>[];nodes.at(first)}
      flow(nodes.slice(first+1).join())
    }else{flow(s("body"))}
  }
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+str(n))
        set math.equation(numbering:n=>[(#(letter+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:14pt,below:12pt,sticky:true,align(center,strong([Appendix#if cuts.len()>1{[ #letter]}#if has(h.body) and h.body!=[Appendix]{[. #h.body]}])))
        if cuts.len()==0{heading[Appendix]}
        flow(pieces.slice(start,end).join())
      }
    }
  }
  if count-only{
    show figure.where(kind:image).or(figure.where(kind:table)):_=>pdf.artifact([#metadata(none)])
    show table:_=>pdf.artifact([#metadata(none)])
    body()
    appendix()
    section("endnotes",[Notes])
  }else if mode=="title"{
    title()
    if named{byline()}
  }else if mode=="disclosure"{
    title(t:[Disclosure Statement])
    title()
    if named{if has(g("disclosure_author")){block(g("disclosure_author"))};s("disclosure")}
  }else if mode=="supplement"{
    title(t:[Supplemental Appendix to “#meta.title”])
    if named and authors.len()>0{align(center,authors.map(a=>a.name).join(", "))}
    s("supplement")
    refs()
  }else{
    title()
    byline()
    abstract()
    body()
    s("figures")
    s("tables")
    appendix()
    section("endnotes",[Notes])
    refs()
    if mode=="complete"{section("supplement",[Supplemental Appendix]);if named{section("disclosure",[Disclosure Statement])}}
    else if has(s("supplement")){block(width:100%,above:8pt,[Supplemental Appendix is submitted separately.])}
  }
}
