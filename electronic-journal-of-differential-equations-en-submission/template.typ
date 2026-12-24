#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif, mono-stack
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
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
  let text-width=423pt
  let run-title=if filled(get("running_title")) {get("running_title")} else {meta.title}
  let run-author=if blind {""} else if filled(get("running_authors")) {get("running_authors")}
    else {names.map(nm).join(", ")}
  let kw=meta.at("keywords_list",default:())
  let msc=get("msc")
  let fmt(body,size:9.96pt)=text(size:size,top-edge:size,bottom-edge:0pt,body)
  set document(title:meta.title,author:names.map(nm))
  set page(paper:"a4",margin:(left:90pt,right:210mm - 90pt - text-width,top:93.92pt,bottom:297mm - 737.51pt),
    header-ascent:13.95pt,footer-descent:4.98pt,
    header:context {
      let n=counter(page).get().first()
      if n>1 {
        let u=if calc.even(n) {run-author} else {run-title}
        let f=fmt(upper(u),size:6.97pt)
        let h=if not filled(u) or measure(box(f)).width>text-width - 38pt {[]} else {f}
        grid(columns:(12pt,1fr,12pt),if calc.even(n) {fmt(str(n),size:6.97pt)} else {[]},
          align(center,h),if calc.odd(n) {align(right,fmt(str(n),size:6.97pt))} else {[]})
      }
    },
    footer:context {if counter(page).get().first()==1 {align(center,fmt("1",size:6.97pt))}})
  set text(font:(latin-serif.at(4),..latin-serif),size:9.96pt,top-edge:9.96pt,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:(amount:11.96pt,all:true),leading:2pt,spacing:2pt)
  set heading(numbering:"1.1")
  let plain-head(body,space:14pt)=block(width:100%,above:space,below:7.97pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    align(center,fmt(text(weight:"regular",smallcaps(body))))
  })
  show heading:it=>context {
    let h=numbering(it.numbering,..counter(heading).at(it.location()))
    if it.level==1 {plain-head([#h. #it.body])}
    else {block(width:100%,above:9.96pt,below:5.98pt,sticky:true,fmt(strong[#h. #it.body]))}
  }
  set math.equation(numbering:"(1)")
  set figure(numbering:"1",gap:7.97pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    align(center,fmt([#smallcaps(it.supplement) #it.counter.display(it.numbering). #it.body],size:7.97pt))
  }
  show table:set par(first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry:set par(first-line-indent:(amount:11.96pt,all:true),leading:1.99pt,spacing:1.99pt)
  show footnote.entry:set text(size:7.97pt,top-edge:7.97pt,bottom-edge:0pt)
  v(31.88pt)
  block(width:100%,below:21.92pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:3.99pt,spacing:3.99pt)
    align(center,strong(upper(meta.title)))
  })
  if names.len()>0 {
    block(width:100%,below:19.4pt,sticky:true,{
      set par(first-line-indent:0pt,justify:false,leading:1.99pt,spacing:1.99pt)
      align(center,fmt(upper(names.map(nm).join(", ",last:" and ")),size:7.97pt))
    })
  }
  if "abstract" in slots {
    block(width:100%,inset:(x:35.87pt),below:25.33pt,breakable:true,{
      set par(first-line-indent:0pt,leading:1.99pt,spacing:1.99pt)
      fmt([#smallcaps[Abstract.] #slots.abstract],size:7.97pt)
    })
  }
  if filled(msc) or kw.len()>0 {
    footnote(numbering:_=>[],{
      h(3.59pt)
      if filled(msc) { [2020 #emph[Mathematics Subject Classification.] #msc.] }
      if filled(msc) and kw.len()>0 { linebreak(); h(11.96pt) }
      if kw.len()>0 { [#emph[Key words and phrases.] #kw.join(", ").] }
    })
    counter(footnote).update(0)
  }
  if not blind and filled(get("preliminary_note")) {footnote(get("preliminary_note"))}
  slots.body
  if not blind and "acknowledgements" in slots {plain-head([Acknowledgements]);slots.acknowledgements}
  if not blind and filled(get("ai_statement")) {plain-head([Use of Artificial Intelligence]);get("ai_statement")}
  if "appendix" in slots {
    let ac=counter("ejde-appendix")
    show heading.where(level:1):it=>context {
      ac.step()
      plain-head([Appendix #ac.display("A"). #it.body])
    }
    context {
      if query(selector(heading.where(level:1)).after(here())).len()==0 {
        ac.step();plain-head([Appendix #ac.display("A")])
      }
    }
    slots.appendix
  }
  if (slots.bibliography not in (none,[])) {
    plain-head([References])
    set text(size:7.97pt,top-edge:7.97pt,bottom-edge:0pt)
    render-bib(slots.at("bib_manual", default: none), leading: 1.99pt, entry-spacing: 1.99pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:1.99pt,entry-spacing:1.99pt)}
  }
  if names.len()>0 {
    block(width:100%,above:7.97pt,{
      set par(first-line-indent:(amount:11.96pt,all:true),justify:false,leading:1.99pt,spacing:1.99pt)
      set text(size:7.97pt,top-edge:7.97pt,bottom-edge:0pt)
      for n in units { par(smallcaps(addr(n))) }
      for a in names {
        let em=a.at("email",default:"")
        if filled(em) {par([#emph[Email address]: #text(font:mono-stack,mail(em))])}
      }
    })
  }
}
