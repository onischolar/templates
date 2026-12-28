
#import "/__oni__/prelude.typ": latin-serif, oni-parts, number-text
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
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
  let math-review=get("review_format")=="mreferee"
  let ts=if math-review {10.91pt} else {11.96pt}
  let leading=(if math-review {19.18pt} else {24.41pt})-ts
  let width=if math-review {156mm} else {466.25pt}
  let rise=ts - 8.96pt
  let page-top=100.9pt - rise
  let bottom=if math-review {297mm - 100.9pt - 230mm} else {297mm - 100.9pt - 679.45pt}
  let running=if filled(get("running_title")) {get("running_title")} else {meta.title}
  let run-author=if not blind and filled(get("running_authors")) {get("running_authors")} else {""}
  set document(title:meta.title,author:names.map(nm))
  set page(paper:"a4",margin:(top:page-top,bottom:bottom,left:72pt,right:210mm-72pt-width),
    header-ascent:14.95pt - rise,footer:none,
    header: context {
      let folio=counter(page).get().first()
      let hs=if folio==1 {7.97pt} else {ts}
      set text(font:latin-serif,size:hs,top-edge:hs,bottom-edge:0pt)
      set par(first-line-indent:0pt,justify:false)
      let fits(s)=measure(box(text(s))).width < width - 42pt
      if folio==1 {
        grid(columns:(1fr,auto),[submitted to #emph[Geophys. J. Int.]],str(folio))
      } else if calc.even(folio) {
        grid(columns:(auto,1fr),column-gutter:1.5em,str(folio),if fits(run-author) {emph(run-author)} else {[]})
      } else {
        grid(columns:(1fr,auto),column-gutter:1.5em,
          if fits(running) {align(right,emph(running))} else {[]},str(folio))
      }
    })
  set text(font:latin-serif,size:ts,top-edge:ts,bottom-edge:0pt,lang:"en",region:"GB")
  set par(justify:true,first-line-indent:(amount:17.93pt,all:false),leading:leading,spacing:leading)
  set par.line(numbering:n=>text(size:4.98pt,str(n)),numbering-scope:"document",number-margin:left,number-clearance:10.85pt)
  set heading(numbering:if get("section_numbers")==false {none} else {"1.1"})
  let aph=state("gji-appendix",0)
  let eq=counter(math.equation)
  let app-letter(n)=numbering("A",n)
  let app-number(it)={
    let loc=it.location()
    "(" + app-letter(aph.at(loc)) + str(eq.at(loc).first()) + ")"
  }
  let head(body,level:1)=block(width:100%,above:if level==1 {23.91pt + leading} else {17.93pt},below:if level!=1 {5.98pt} else if math-review {14.27pt} else {18.42pt},sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    set text(size:ts,top-edge:ts,bottom-edge:0pt)
    if level==1 {strong(upper(body))} else if level==2 {strong(body)} else {emph(body)}
  })
  show heading:it=>context {
    let disp=if it.numbering==none {[]} else {[#numbering(it.numbering,..counter(heading).at(it.location())) #h(.45em)]}
    head(disp+it.body,level:it.level)
  }
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):it=>context {
    if aph.at(it.location())==0 {it} else {
      block(width:100%,above:5pt,below:5pt,grid(columns:(1fr,auto,1fr),
        [],align(center,math.equation(block:false,it.body)),align(right,app-number(it))))
    }
  }
  show ref:it=>context {
    let e=it.element
    if e!=none and e.func()==math.equation {
      let loc=e.location()
      link(loc,if aph.at(loc)>0 {app-number(e)} else {numbering("(1)",eq.at(loc).first())})
    } else if e!=none and e.func()==heading and e.numbering==none {link(e.location(),e.body)}
    else {it}
  }
  set figure(gap:6pt,numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  let small=if math-review {9.96pt} else {10.91pt}
  show figure.caption:it=>{
    set text(size:small,top-edge:small,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,sticky:it.kind==table,align(left,[#strong[#if it.supplement==[Fig.] {[Figure]} else {it.supplement} #it.counter.display(it.numbering).] #it.body]))
  }
  let graphic-alt(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(graphic-alt).flatten()+graphic-alt(c.at("body",default:none))}
  let meaningful-alt(values,title)=values.filter(a=>a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!=number-text(title).replace(regex("[[:space:]]+")," ")).dedup()
  show figure.where(kind:image): f=>context {
    let p=oni-parts(f)
    if p==none {f} else {
      let alts=meaningful-alt(graphic-alt(p.body),p.title)
      show figure.caption:c=>[ #c#block(width:100%,above:4pt,align(left,text(size:small,[*Alt text:* #if alts.len()>0{alts.join("; ")}else{[Please add a description of this figure for readers who cannot see it.]}]))) ]
      f
    }
  }
  set table(stroke:(_,y)=>(top:if y==0 { .5pt },bottom:if y==0 { .5pt }),inset:(x:4pt,y:3pt))
  show table:set text(size:small,top-edge:small,bottom-edge:0pt)
  show table.cell:it=>{
    let b=it.body
    let numeric=b.has("text") and b.text.match(regex("^[+−-]?([0-9]+([.,][0-9]+)?|[.,][0-9]+)([eE][+−-]?[0-9]+)?%?$"))!=none
    if it.align==auto and numeric {align(right,it)} else {it}
  }
  show table:set par.line(numbering:none)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:it=>block(breakable:true,stroke:(bottom:.5pt),it)
  let marks=("⋆","†","‡","§","¶","‖","**","††","‡‡","§§","¶¶","‖‖")
  set footnote(numbering:n=>marks.at(n - 1,default:"***"))
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:7.97pt,top-edge:7.97pt,bottom-edge:0pt)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set par(first-line-indent:0pt,justify:false)

  v(33.58pt + rise)
  block(width:100%,below:39.95pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    let s=17.22pt
    text(size:s,top-edge:s,bottom-edge:0pt,strong(meta.title))
  })
  if names.len()>0 {
    block(width:100%,below:if math-review {16.44pt} else {15.49pt},{
      set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
      text(size:14.35pt,top-edge:14.35pt,bottom-edge:0pt,names.map(a=>{
        let tag=rows(a).map(u=>u.name).dedup().map(n=>str(units.position(x=>x==n)+1)).join(",")
        let email=a.at("email",default:"")
        [#nm(a)#if tag!="" {super(tag)}#if is-corr(a) and filled(email) {h(.14em);footnote([E-mail: #mail(email)])}]
      }).join(", "))
    })
    {
      set par(first-line-indent:0pt,justify:false)
      set text(size:small,top-edge:small,bottom-edge:0pt)
      for (i,n) in units.enumerate() {block(width:100%,below:if math-review {14.45pt} else {13.5pt})[#super(str(i+1)) #emph(addr(n))]}
      if filled(get("correspondence_address")) {
        block(width:100%,above:4pt,below:4pt)[#emph[Correspondence:] #get("correspondence_address")]
      }
    }
  }
  else if not blind and filled(get("correspondence_address")) {
    set par(first-line-indent:0pt,justify:false)
    set text(size:small,top-edge:small,bottom-edge:0pt)
    block(width:100%,above:4pt,below:4pt)[#emph[Correspondence:] #get("correspondence_address")]
  }
  let kw=meta.at("keywords_list",default:())
  if "abstract" in slots or kw.len()>0 {
    block(width:100%,inset:(left:17.93pt),above:if names.len()>0 {62.5pt - ts} else {24pt},below:if math-review {47.59pt} else {42.34pt},breakable:true,{
      set par(first-line-indent:0pt,justify:true)
      if "abstract" in slots {
        block(sticky:true,below:10.7pt,strong[SUMMARY])
        set text(size:11.96pt,top-edge:11.96pt,bottom-edge:0pt)
        set par(leading:10.7pt,spacing:10.7pt)
        slots.abstract
      }
      if kw.len()>0 {block(width:100%,above:16.68pt,text(size:11.96pt,top-edge:11.96pt,bottom-edge:0pt)[#strong[Key words:] #kw.join(" – ")])}
    })
  }
  slots.body
  if not blind and "acknowledgements" in slots {head([Acknowledgements]);slots.acknowledgements}
  if filled(get("data_availability")) {head([Data Availability]);get("data_availability")}
  if slots.at("bibliography",default:none) not in (none,[]) {
    head([References])
    { {set par(first-line-indent:0pt,leading:leading,spacing:leading,hanging-indent:1em);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:1em,leading:leading,entry-spacing:leading)}}
  }
  if "appendix" in slots {
    let count=counter("gji-appendix-heading")
    let next(body)=context {
      let n=count.get().first()+1
      count.step()
      aph.update(n)
      eq.update(0)
      head([APPENDIX #app-letter(n)#if body!=[] {[: #body]}])
    }
    {
      set heading(numbering:none)
      show heading.where(level:1):it=>next(it.body)
      context {
        let nodes=query(selector(heading.where(level:1)).after(here()))
        if nodes.len()==0 {next([])}
      }
      slots.appendix
    }
  }
}
