#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:none)
  let eq(a)=a.at("equalContribution",default:a.at("equal_contribution",default:false))==true
  let corr(a)=a.at("corresponding",default:false)==true
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x!="").dedup()
  let aff=authors.map(units).flatten().dedup()
  let emails=authors.map(a=>a.at("email",default:"")).filter(e=>e!="").dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:25mm,bottom:37mm),columns:2,header:none,footer:none)
  set columns(gutter:10mm)
  set text(font:latin-serif,size:9pt,lang:"en",top-edge:.75em,bottom-edge:.14em)
  set par(justify:true,leading:2.4pt,spacing:2.4pt,first-line-indent:0pt)
  set heading(numbering:"1.1.")
  show heading:set text(font:latin-serif,size:9pt,weight:"bold")
  show heading:set block(above:9pt,below:6pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  set footnote.entry(clearance:8pt,gap:3pt)
  show footnote.entry:set text(size:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(scope:"parent",placement:auto): f=>{
    let label=if f.kind==table{[Table]}else{[Figure]}
    let cap=if f.caption==none{[]}else{context{
      set par(justify:false,first-line-indent:0pt)
      align(center,text(size:9pt,[#label #numbering(f.numbering,..f.caption.counter.at(f.location())): #f.caption.body]))
    }}
    if f.kind==table{pagebreak(weak:true)}
    place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,{
      if f.kind==table{cap;v(4pt)}
      align(center,f.body)
      if f.kind!=table{v(4pt);cap}
    }))
    place.flush()
  }
  show figure.caption:set text(size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(justify:false)
  show table:set text(size:8pt)
  set table(inset:(x:3pt,y:2pt))
  let author(a)={
    let ids=units(a).map(u=>str(aff.position(x=>x==u)+1))
    if eq(a){ids.push("*")}
    if corr(a){ids.push("**")}
    let id=a.at("orcid",default:"")
    [#emph(a.name)#if id not in ("",none){[#h(2pt)#link(if id.starts-with("https://"){id}else{"https://orcid.org/"+id},text(font:latin-sans,size:6pt,fill:rgb("#467215"))[ID])]}#if ids.len()>0{super(ids.join(","))}]
  }
  let front={    
    set par(justify:false,leading:3pt,spacing:3pt)
    set par.line(numbering:none)
    v(5mm)
    align(center,text(size:14.4pt,weight:"bold",meta.title))
    v(13pt)
    if blind{
      align(center,text(size:12pt,style:"italic")[Anonymous submission to Interspeech 2027])
    }else{
      if authors.len()>0{
        align(center,text(size:12pt,authors.map(author).join([, ])))
      }
      if aff.len()>0{
        v(8pt)
        align(center,text(size:12pt,aff.enumerate().map(((i,u))=>[#super(str(i+1))#h(.25em)#u]).join(linebreak())))
      }
      if emails.len()>0{
        v(2pt)
        align(center,text(font:mono-stack,size:8.5pt,emails.map(e=>link("mailto:"+e,e)).join(", ")))
      }
    }
    v(9pt)
  }
  place(top+left,scope:"parent",float:true,clearance:0pt,
    block(width:100%,height:auto,{
      block(width:100%,inset:0pt,above:0pt,below:0pt,front)
      context{
        let occupied=measure(front,width:170mm).height
        v(calc.max(0pt,5cm+5mm - occupied))
      }
    }))
  if not blind{
    if authors.any(eq){footnote(numbering:n=>"*",[These authors contributed equally.])}
    if authors.any(corr){footnote(numbering:n=>"**",[indicates the corresponding author.])}
    counter(footnote).update(0)
  }
  set par.line(numbering:n=>text(font:latin-sans,size:5pt,str(n)),number-clearance:10pt) if blind
  if s("abstract") not in (none,[]){
    heading(numbering:none,[Abstract])
    {
      set par(leading:3.66pt,spacing:3.66pt)
      slots.abstract
    }
    if meta.keywords_list.len()>0{parbreak();[*Index Terms:* #meta.keywords_list.join(", ")]}
  }
  {
    set par(leading:3.66pt,spacing:3.66pt,first-line-indent:(amount:15pt,all:false))
    show heading:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
    show table:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
    slots.body
    if s("appendix") not in (none,[]){slots.appendix}
  }
  if not blind and s("acknowledgements") not in (none,[]){
    heading([Acknowledgments]);slots.acknowledgements
  }
  if s("ai-disclosure") not in (none,[]){
    heading([Generative AI Use Disclosure]);s("ai-disclosure")
  }
  if s("bibliography") not in (none,[]){
    heading([References])
    render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:2pt)
  }
}
