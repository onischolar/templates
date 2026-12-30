#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:12.7mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:10mm,all:true),leading:1.8pt,spacing:3pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:9pt,below:3pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:1):set block(above:12pt,below:6pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set text(size:10pt,top-edge:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure:set block(above:6pt,below:12pt)
  show figure.where(kind:table):set align(left)
  set table(align:left,inset:4pt,stroke:1pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt)
  show:oni-figures.with(translated:(image:[Sl.],table:[Tablica]))
  set math.equation(numbering:"(1.)",number-align:right)
  show math.equation.where(block:true):set align(left)
  show math.equation.where(block:true):set block(inset:(left:20mm),above:6pt,below:6pt)
  let section(t,k)=if present(k){heading(numbering:none,upper(t));s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,sticky:true,below:10pt,text(size:14pt,top-edge:14pt,t))}
  let line-rule()=line(length:100%,stroke:.5pt)
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[REFERENCES]
    if present("bibliography"){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:3pt,hanging-indent:10mm)}
    else{s("bib_manual")}
  }
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let units=people.map(aff).flatten().dedup()
  let mark(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
  let identity()=if named{
    set par(first-line-indent:0pt,justify:false)
    if people.len()>0{
      block(width:100%,below:10pt,emph(people.map(a=>[#a.name#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){footnote(numbering:_=>"*",[Corresponding author: #a.name#if has(a.at("email",default:"")){[; #a.email]}])}]).join([, ])))
    }
    for (i,u) in units.enumerate(){block(width:100%,text(size:10pt,emph([#super(str(i+1))#u])))}
    for a in people{
      if has(a.at("present_address",default:"")){block(text(size:10pt,[Present address (#a.name): #a.present_address]))}
    }
  }
  let contact()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let vals=(a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")).filter(has)
      if vals.len()>0{block([#a.name: #vals.join("; ")])}
    }
    section("Author details","contact-details")
    section("Author note","author-note")
  }
  let front()={
    set par(first-line-indent:0pt)
    block(width:100%,fill:rgb("#c2dff1"),inset:10pt,below:6pt,align(center,{
      text(size:10pt,[journal homepage: #link("https://www.fsb.unizg.hr/brodogradnja/")[www.brodogradnja.fsb.hr]])
      parbreak()
      text(size:14pt,[Brodogradnja])
      parbreak()
      text(size:10pt,[An International Journal of Naval Architecture and Ocean Engineering for Research and Development])
    }))
    line-rule()
    title()
    identity()
    if has(g("udc")){block([UDC: #g("udc")])}
    if present("abstract") or meta.keywords_list.len()>0{
      line-rule()
      grid(columns:(2.0fr,4.75fr),gutter:12mm,
        {set text(size:10pt);set par(first-line-indent:0pt,justify:false)
          strong([ARTICLE INFO]);line-rule()
          if meta.keywords_list.len()>0{[Keywords:];for k in meta.keywords_list{linebreak();k}}},
        {set text(size:10pt,top-edge:10pt);set par(first-line-indent:0pt,leading:1.5pt)
          strong([ABSTRACT]);line-rule();s("abstract")})
      line-rule()
    }
  }
  let appendix(material)=if has(material){
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1.",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1.",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")+"."})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([APPENDIX #letter#if h.body!=[Appendix]{[: #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let cover()={
    title(t:[Cover letter]);title()
    identity();contact()
    if named{s("cover-letter")}
  }
  if mode=="cover"{cover()}
  else{
    front()
    counter(footnote).update(0)
    counter(heading).update(0)
    s("body");s("figures");s("tables")
    if named{section("ACKNOWLEDGMENTS","acknowledgements")}
    if named{section("FUNDING","funding");section("DECLARATIONS OF INTEREST","conflicts")}
    else{section("DECLARATIONS OF INTEREST","conflicts-blind")}
    refs()
    appendix(s("appendix"))
    section("SUPPLEMENTARY MATERIAL","supplement")
    contact()
    if mode=="review-copy" and named and present("cover-letter"){pagebreak(weak:true);cover()}
  }
}
