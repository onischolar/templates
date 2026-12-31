#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","author-info","administrative","cover")
  let authors=if named{meta.authors}else{()}
  let lead=1.8pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead+10pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and mode in ("manuscript","complete")
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:10pt,below:10pt,sticky:true)
  show heading:set text(weight:"bold",size:14pt)
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:2):set text(size:16pt)
  show heading.where(level:4).or(heading.where(level:5)):set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5)):set text(size:12pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set table(stroke:.5pt,align:left+top,inset:(x:5pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  set math.equation(numbering:"(1)")
  let art-layout(p)={
    let caption={p.words;p.captions}
    let gap=if p.caption!=none or p.translated!=none{v(6pt,weak:false)}else{[]}
    if p.above{caption;gap;p.body}else{p.body;gap;caption}
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  }
  show:oni-figures.with(layout:art-layout)
  let head(t)=heading(numbering:none,t)
  let section(t,k)=if has(s(k)){head(t);s(k);parbreak()}
  let title()={
    block(width:100%,sticky:true,text(size:20pt,weight:"bold",[Title]))
    block(width:100%,sticky:true,text(size:16pt,weight:"bold",meta.title))
  }
  let ident()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (label,value) in (("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Postal address",a.at("address",default:"")),("Present address",a.at("present_address",default:"")),("Email",a.at("email",default:"")),("Telephone",a.at("phone",default:"")),("ORCID",a.at("orcid",default:""))){
        if has(value){block([#label: #value])}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
      if has(a.at("note",default:"")){block(a.note)}
    }
    section("Author profiles and biographies","author-biography")
    section("Contact details","contact-details")
  }
  let abs()=if has(s("abstract")){
    block(width:100%,sticky:true,text(size:20pt,weight:"bold",[Abstract]))
    s("abstract")
  }
  let additional-keywords()=if meta.keywords_list.len()>0{
    block(width:100%,sticky:true,text(size:20pt,weight:"bold",[Additional keywords]))
    list(..meta.keywords_list.map(k=>text(k)))
  }
  let plain(c)=if c==none{""}else if c.func()==text{c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let body-with-ai()={
    let b=s("body")
    let ai=safe("ai-methods")
    let parts=b.at("children",default:(b,))
    let done=false
    for p in parts{
      p
      if not done and has(ai) and p.func()==heading and lower(plain(p.body)) in ("method","methods","methodology","materials and methods","research methods","research methodology"){
        block(width:100%,[*AI use in methods:* #ai]);done=true
      }
    }
    if not done and has(ai){block(width:100%,[*Methodological AI disclosure:* #ai])}
  }
  let declarations()={
    let ack=if named{s("acknowledgements")}else{s("acknowledgements-blind")}
    let fund=safe("funding")
    let ai=safe("ai-declaration")
    if has(ack) or has(fund) or has(ai){
      head([Acknowledgments])
      if has(ack){ack;parbreak()}
      if has(fund){block([*Funding:* #fund])}
      if has(ai){block([*AI use disclosure:* #ai])}
    }
    for (label,k) in (("Data availability","data-availability"),("Software availability","software-availability"),("Code availability","code-availability"),("Ethical considerations","ethics"),("Conflicts of interest","conflicts")){
      let v=safe(k)
      if has(v){head(label);v;parbreak()}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    head([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let c=s("appendix")
    let pieces=c.at("children",default:(c,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(heading).update((i,0))
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:10pt,below:10pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,stop).join()
      }
    }
  }
  if mode=="author-info"{title();ident();return}
  if mode=="administrative"{title();if named{ident();section("Administrative material","administrative-material")}else{[Identifying administrative material is withheld from the anonymous main manuscript.]};return}
  if mode=="cover"{title();if named{ident();section("Cover letter","cover-letter")}else{[Identifying correspondence is withheld from the anonymous manuscript.]};return}
  if mode=="supplement"{
    head([Electronic supplementary material]);title();s("supplement");return
  }
  title();ident();abs();additional-keywords()
  body-with-ai();s("figures");s("tables");appendix();section("Notes","notes")
  declarations();refs()
  if mode=="complete"{
    section("Electronic supplementary material","supplement")
    if named{section("Administrative material","administrative-material");section("Cover letter","cover-letter")}
  }else{
    if has(s("supplement")){block([Electronic supplementary material is supplied separately.])}
    if named and has(s("administrative-material")){block([Administrative material is supplied separately.])}
    if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  }
}
