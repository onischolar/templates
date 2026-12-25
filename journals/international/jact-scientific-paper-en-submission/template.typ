#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif, latin-sans
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: 2 * step, below: step, it)
    } else {
      set place(clearance: calc.max((2 * step).to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let get(k)=meta.at(k,default:"")
  let filled(s)=s not in ("",none,[])
  let blind=get("is_blind")==true
  let names=if blind {()} else {meta.at("authors",default:())}
  let nm(a)=if filled(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let rows(a)=a.at("affiliation_list",default:()).filter(u=>filled(u.name))
  let institutions=names.map(rows).flatten()
  let units=institutions.map(u=>u.name).dedup()
  let addr(n)={
    let x=institutions.find(u=>u.name==n and filled(u.at("name_en",default:"")))
    if x==none {n} else {x.name_en}
  }
  let is-corr(a)=a.at("corresponding",default:false)==true
  let mail(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),x=>x.text+str(sym.zws)))
  let fmt(body,size:9.5pt)=text(size:size,top-edge:size,bottom-edge:0pt,body)
  let kw=meta.at("keywords_list",default:())
  let contacts=names.filter(is-corr)
  let line-gap=2pt
  set page(paper:"a4",margin:(top:25mm,left:25mm,right:25mm,bottom:25mm + 7pt),header-ascent:17.07pt,footer-descent:40%,
    header: {
      align(center,text(font:latin-sans,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,[Japan Concrete Institute]))
    },
    footer:context {align(center,fmt(counter(page).display("1"),size:10.5pt))})
  set text(font:("Garamond",)+latin-serif,size:9.5pt,top-edge:9.5pt,bottom-edge:0pt,lang:"en")
  set document(title:meta.title,author:names.map(nm))
  set par(justify:false,first-line-indent:(amount:14.2pt,all:false),leading:line-gap,spacing:line-gap)
  set par.line(numbering:n=>fmt(str(n),size:10.5pt),numbering-scope:"document",number-margin:left,number-clearance:15.2pt)
  let rule(body,level:1,above:11.5pt,below:auto)=block(width:100%,above:above,
    below:if below!=auto {below} else if level==2 {3pt} else {11.5pt},sticky:true,{
    let size=if level==1 {12pt} else if level==2 {11pt} else {10pt}
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    fmt(if level<=2 {strong(body)} else {text(weight:"regular",body)},size:size)
  })
  set heading(numbering:"1.1")
  show heading:it=>context {
    let n=numbering(it.numbering,..counter(heading).at(it.location()))
    rule(grid(columns:(if it.level==1 {18pt} else if it.level==2 {23pt} else {30pt},1fr),[#n#if it.level==1 {[.]}],it.body),level:it.level)
  }
  set math.equation(numbering:"(1)")
  set figure(numbering:"1",gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    align(left,[#fmt([*#it.supplement #it.counter.display(it.numbering)*])#linebreak()#fmt(it.body)])
  })
  set table(stroke:(_,y)=>(top:if y==0 {.5pt},bottom:if y==0 {.5pt}),inset:(x:4pt,y:3pt))
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table:set par.line(numbering:none)
  show table:it=>block(breakable:true,stroke:(bottom:.5pt),it)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:7pt,top-edge:7pt,bottom-edge:0pt)
  v(.23pt)
  block(width:100%,below:34.05pt,sticky:true,{
    set par(first-line-indent:0pt)
    fmt(emph(strong[Scientific paper]),size:10.5pt)
  })
  block(width:100%,below:19.85pt,sticky:true,{
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    fmt(strong(meta.title),size:16pt)
  })
  if names.len()>0 {
    block(width:100%,below:19.85pt,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
      fmt(names.map(a=>{
        let tags=rows(a).map(u=>u.name).dedup().map(n=>str(units.position(x=>x==n)+1)).join(",")
        let mark=tags+if is-corr(a) {"*"} else {""}
        [#nm(a)#if mark!="" {super(mark)}]
      }).join(", ",last:" and "),size:10pt)
    })
    for (i,n) in units.enumerate() {
      block(width:100%,below:1pt,{
        set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
        set text(size:7pt,top-edge:7pt,bottom-edge:0pt)
        grid(columns:(7.4pt,1fr),str(i+1),addr(n))
      })
    }
    if units.len()>0 {v(29.6pt)}
  }
  if "abstract" in slots {
    rule([Abstract],above:0pt,below:3.2pt)
    {set par(first-line-indent:0pt);slots.abstract}
  }
  if kw.len()>0 {
    rule([Keywords],above:16.1pt,below:4.35pt)
    {set par(first-line-indent:0pt);fmt(kw.join(", "),size:12pt)}
  }
  if contacts.len()>0 or not blind and filled(get("correspondence_details")) {
    block(width:100%,above:18pt,below:0pt,{
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      fmt([\*Corresponding author#if contacts.len()>1 {[s]}#if contacts.len()>0 {[:] + contacts.map(a=>[#nm(a)#if filled(a.at("email",default:"")) {[, #mail(a.email)]}]).join("; ")}
        #if filled(get("correspondence_details")) {[#linebreak()#get("correspondence_details")]}],size:10.5pt)
    })
  }
  slots.body
  if not blind and "acknowledgements" in slots {rule([Acknowledgments],level:2);slots.acknowledgements}
  if "appendix" in slots {rule([Appendix]);slots.appendix}
  if (slots.bibliography not in (none,[])) {
    rule([References],level:2)
    set par(first-line-indent:0pt)
    set text(size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
    render-bib(slots.at("bib_manual", default: none), leading: 3pt, entry-spacing: 3pt, hanging-indent: 7.1pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:7.1pt,leading:3pt,entry-spacing:3pt)}
  }
}
