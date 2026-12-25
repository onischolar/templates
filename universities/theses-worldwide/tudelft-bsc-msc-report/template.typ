#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let display-font=("Roboto Slab",)+latin-serif
  let body-font=("Arial",)+latin-sans
  let g(k,d:"")={let v=meta.at(k,default:none);if v==none{d}else{v}}
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let authors=if blind{()}else{meta.authors.map(a=>a.name).filter(x=>x!=none and x!="")}
  let name=if authors.len()>0{authors.join(", ")}else{""}
  let monochrome=g("monochrome",d:false)
  let brand=if monochrome{black}else{rgb("#00a6d6")}
  let tint=if monochrome{luma(167)}else{rgb("#80d3ea")}
  let frame=(paper:"a4",margin:(inside:21mm,outside:31.5mm,top:22mm,bottom:29.7mm),binding:left,numbering:none)
  let front=(paper:"a4",margin:(x:21mm,top:22mm,bottom:29.7mm),header:none,footer:none,numbering:none)
  let c(t,size:10pt,f:body-font,w:"regular",color:black,to:center)=align(to,block(width:100%,{
    set par(justify:false,first-line-indent:0pt,leading:5pt,spacing:5pt)
    text(t,size:size,font:f,weight:w,fill:color)
  }))
  let serial(l)=counter(page).at(l).first()
  let active(l)=query(<delft-report-main>).any(x=>x.location().page()<=l.page())
  let number(l)=numbering(if active(l){"1"}else{"i"},serial(l))
  let outside(l)=if calc.odd(l.page()){right}else{left}
  let label-head(x)=if x.numbering==none{[]}else{numbering(x.numbering,..counter(heading).at(x.location()))}
  let head(l)={
    if active(l){
      let x=query(heading.where(level:1)).filter(h=>h.location().page()<=l.page()).at(-1,default:none)
      if x!=none and x.location().page() < l.page(){
        set text(size:10pt,style:"italic")
        align(if calc.odd(l.page()){right}else{left},[#label-head(x)#h(.5em)#x.body])
      }
    }
  }
  let new()=pagebreak(weak:true)
  let degree=if g("degree",d:"msc")=="bsc"{[Bachelor of Science]}else{[Master of Science]}
  let short-title(s)=text(meta.title,font:display-font,hyphenate:false,size:if meta.title.len()>85{s - 18pt}else if meta.title.len()>52{s - 8pt}else{s})
  set document(title:meta.title,author:authors)
  set text(font:body-font,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1.35em,all:true),leading:2pt,spacing:2pt)
  if not blind and p("cover_pdf")!="" {oni-embed-pdf-pages(p("cover_pdf"))}
  else{
    page(paper:"a4",margin:0pt,header:none,footer:none,numbering:none,{
      place(top+left,rect(width:100%,height:136mm,fill:brand,stroke:none))
      block(width:100%,fill:brand,breakable:false,inset:(x:30mm,top:25mm,bottom:10mm),{
        let ink=if monochrome{white}else{black}
        set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:8pt)
        text(fill:white,short-title(57pt))
        if g("subtitle")!=""{v(4pt);text(size:25pt,font:display-font,fill:white,g("subtitle"))}
        if name!=""{v(12pt);text(size:23pt,fill:ink,name)}
        if p("cover_text")!=""{v(13pt);text(size:12pt,fill:ink,p("cover_text"))}
        if p("isbn")!=""{v(5pt);text(p("isbn"),size:12pt,fill:ink)}
      })
      if not blind {
        v(1fr)
        block(width:100%,inset:(x:30mm,bottom:32mm),{set par(first-line-indent:0pt);text(size:24pt,weight:"bold")[TU Delft]})
      }
    })
  }
  if g("inner_title",d:true){
    page(..front,{
      set par(justify:false,first-line-indent:0pt,leading:6pt,spacing:6pt)
      v(1mm);align(center,short-title(57pt))
      if g("subtitle")!=""{c(g("subtitle"),size:22pt,f:display-font)}
      v(7mm)
      if name!=""{c([by]);v(4mm);c(name,size:25pt)}
      v(8mm);c([to obtain the degree of #degree])
      if not blind{c([at the TU Delft,])}
      if p("defense")!=""{c([to be defended publicly on #p("defense").])}
      v(1fr)
      if not blind{
        let rows=(( [Student number:],p("student_number")),([Project duration:],p("duration")),([Thesis committee:],p("committee")))
        let present=rows.filter(((_,v))=>v!="")
        if present.len()>0{
          align(center,grid(columns:(38mm,81mm),row-gutter:3pt,align:left,
            ..present.map(((k,v))=>(k,block({set par(justify:false,first-line-indent:0pt);v}))).flatten()))
        }
        if p("embargo_until")!=""{v(10mm);c(emph([This thesis is confidential and cannot be made public until #p("embargo_until").]))}
        if p("repo_url")!=""{v(7mm);c([An electronic version of this thesis is available at #link(p("repo_url"),text(fill:brand,p("repo_url"))).])}
        v(13mm);c([TU Delft],size:23pt,w:"bold")
      }
      v(15mm)
    })
  }
  set page(..frame,header:context head(here()),header-ascent:9mm,footer:context align(outside(here()),number(here())),footer-descent:4mm)
  counter(page).update(if g("inner_title",d:true){2}else{1})
  set heading(numbering:"1.1.")
  let plain(x,in-toc:true)=heading(x,numbering:none,outlined:in-toc)
  show heading: x=>context{
    let n=label-head(x)
    if x.level==1{
      block(width:100%,above:16mm,below:5mm,sticky:true,{
        if x.numbering!=none{c(str(n).trim("."),size:95pt,w:"bold",f:display-font,color:tint,to:right)}
        c(x.body,size:21pt,w:"bold",f:display-font,color:brand,to:right)
      })
    }else{
      let sz=(14pt,12pt,10pt).at(x.level - 2,default:10pt)
      block(width:100%,above:10pt,below:if x.level==2{6pt}else{3pt},sticky:true,{
        set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
        text(size:sz,weight:"bold",font:if x.level==2{display-font}else{body-font},fill:if x.level==2{brand}else{black})[
          #if (x.level <= 3){[#n#h(.6em)]}#x.body]
      })
    }
  }
  if "abstract" in slots{plain([Abstract]);slots.abstract;new()}
  if "abstract-en" in slots{plain([Abstract]);slots.at("abstract-en");new()}
  if not blind and ("preface" in slots or "acknowledgements" in slots){
    plain([Preface])
    if "preface" in slots{slots.preface}
    if "acknowledgements" in slots{if "preface" in slots{parbreak()};slots.acknowledgements}
    if name!=""{v(6pt);c(emph(name),to:right)}
    if p("preface_date")!=""{c(emph(p("preface_date")),to:right)}
    new()
  }
  plain([Contents],in-toc:false)
  context for x in query(heading).filter(k=>k.outlined and k.level <= 3){
    block(link(x.location(),pad(left:(x.level - 1)*1.5em,{
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
      set text(weight:if x.level==1{"bold"}else{"regular"})
      [#label-head(x)#if x.numbering!=none{h(.5em)}#x.body#box(width:1fr,repeat[.])#number(x.location())]
    })))
  }
  new();counter(page).update(1)
  [#metadata(none)<delft-report-main>]
  counter(heading).update(0)
  show figure.where(kind:image):set block(above:8pt,below:8pt)
  show figure.caption:set text(font:body-font,size:8pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  if "introduction" in slots{let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if not intro-titled{heading[Introduction]};slots.introduction}
  {show heading.where(level:1):x=>{if x.numbering!=none{new()};x};slots.body}
  if "conclusion" in slots { new();
    let section-content = slots.conclusion
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading[Conclusion] }; section-content
  }
  if "appendix" in slots{
    new();counter(heading).update(0);set heading(numbering:"A.1.")
    let a=slots.appendix
    let xs=if a.func()==[].func(){a.children}else{(a,)}
    let root(x)=x.func()==heading and x.depth==1
    if not xs.any(root){heading[Appendix]}
    else{
      let first=xs.position(root)
      let prefix=xs.slice(0,first)
      let k=prefix.enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if k!=none and prefix.at(k).func()==(context []).func(){k}else{first}
      xs=prefix.slice(at)+(xs.at(first),)+prefix.slice(0,at)+xs.slice(first+1)
    }
    for x in xs{if root(x){new()};x}
  }
  if slots.bibliography not in (none,[]){
    new();plain([Bibliography]);render-bib(slots.bibliography,size:10pt,leading:3pt,entry-spacing:3pt,hanging-indent:1.5em)
  }
}
