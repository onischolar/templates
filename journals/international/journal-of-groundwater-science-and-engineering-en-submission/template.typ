
#import "/__oni__/prelude.typ": latin-serif,latin-sans
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in ("",none,(),[])
  let blind=get("is_blind")==true
  let authors=if blind {()} else {get("authors",d:())}
  let nm(a)={
    let name=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
    let family=a.at("family_name",default:a.at("family",default:""))
    if has(family) {name.replace(family,upper(family),count:1)} else {name}
  }
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let pool=authors.map(own).flatten()
  let units=pool.map(u=>u.name).dedup()
  let address(k)={
    let q=pool.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if q==none {k} else {q.name_en}
  }
  let corr(a)=a.at("corresponding",default:false)==true
  let mail(e)=link("mailto:"+e,e.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let measure-body=13.9pt
  let f=latin-serif
  let sans=latin-sans
  let serif(c,n:10.5pt,w:"regular")=text(font:f,size:n,top-edge:n,bottom-edge:0pt,weight:w,lang:"en",c)
  let label-head(c,n:11.5pt)=text(font:sans,size:n,top-edge:n,bottom-edge:0pt,weight:"bold",c)
  let band(c)=block(width:100%,sticky:true,above:15.6pt,below:7.8pt,label-head(c))
  set document(title:meta.title,author:authors.map(nm))
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:context{align(center,serif(counter(page).display("1"),n:9pt))})
  set text(font:f,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:(amount:1em,all:true),leading:measure-body - 10.5pt,spacing:measure-body - 10.5pt)
  set par.line(numbering:n=>serif(str(n),n:8pt),numbering-scope:"document",number-margin:left,number-clearance:11pt)
  let is-intro(h)=h!=none and h.body.has("text") and h.body.text.match(regex("(?i)^introduction$"))!=none
  let prior()=query(heading.where(level:1)).at(0,default:none)
  let section-number(h)=context {
    let first=prior()
    let ns=counter(heading).at(h.location())
    if not (is-intro(first) and first.location()==h.location()) {
      (ns.first() - if is-intro(first) {1}else{0},..ns.slice(1)).map(str).join(".")
    }
  }
  set heading(numbering:"1.1")
  show heading: it=>context {
    set par(justify:false,first-line-indent:0pt)
    let n=if it.level==1 {12pt} else if it.level==2 {11.5pt} else {10.5pt}
    block(width:100%,above:if it.level==1 {31.2pt} else {15.6pt},below:if it.level==1 {15.6pt}else{7.8pt},sticky:true,
      text(font:sans,size:n,top-edge:n,bottom-edge:0pt,weight:if it.level<=2 {"bold"}else{"regular"},
        [#if it.numbering!=none and not (is-intro(prior()) and prior().location()==it.location()) {section-number(it);h(.7em)}#it.body]))
  }
  show ref: r=>if r.form=="normal" and r.element!=none and r.element.func()==heading {
    let h=r.element
    let label=section-number(h)
    link(h.location(),if is-intro(h) {h.body} else {[Section #label]})
  } else {r}
  set math.equation(numbering:"(1)",number-align:right+bottom)
  set table(stroke:(_,y)=>(top:if y==0 {1.5pt},bottom:if y==0 {.25pt}),inset:(x:4pt,y:3pt))
  show table: it=>block(breakable:true,stroke:(bottom:1.5pt),it)
  show table: set text(font:f,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show table: set par(justify:false,first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show table: set par.line(numbering:none)
  show table.cell: it=>{
    let b=it.body
    let numeric=b.has("text") and b.text.match(regex("^[+−-]?([0-9]+([.,][0-9]+)?|[.,][0-9]+)$"))!=none
    if it.align==auto and numeric {align(right,it)} else {it}
  }
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure.caption: it=>align(center,block(width:100%,sticky:it.kind==table,{
    set text(font:f,size:10pt,top-edge:10pt,bottom-edge:0pt)
    set par(justify:false,first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
    [#strong[#it.supplement #it.counter.display(it.numbering)] #it.body]
  }))
  show footnote.entry: set par.line(numbering:none)
  {
    set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:4pt)
    v(54.1pt)
    block(width:100%,below:8pt,sticky:true,align(center,text(font:sans,size:15pt,top-edge:15pt,bottom-edge:0pt,weight:"bold",meta.title)))
    if authors.len()>0 {
      block(width:100%,below:6pt,align(center,authors.map(a=>{
        let nums=own(a).map(u=>u.name).dedup().map(k=>str(units.position(v=>v==k)+1)).join(",")
        let tag=nums+if corr(a) {"*"}else{""}
        serif([#nm(a)#if tag!="" {super(tag)}],n:10pt)
      }).join(", ")))
      for (i,k) in units.enumerate() {
        block(width:100%,below:3.5pt,align(center,serif([#super(str(i+1)) #address(k)],n:8pt)))
      }
      for a in authors.filter(corr) {
        let e=a.at("email",default:"")
        if has(e) {block(width:100%,below:4pt,pad(left:13.35pt,serif([Corresponding author: #nm(a), #mail(e)],n:8pt)))}
      }
    }
    if "abstract" in slots {block(width:100%,above:23.4pt,below:0pt,pad(x:13.35pt,strong[Abstract: #slots.abstract]))}
    let keys=get("keywords_list",d:())
    if keys.len()>0 {block(width:100%,above:15.6pt,below:23.4pt,pad(x:13.35pt,strong[Keywords: #keys.join("; ")]))}
  }
  slots.body
  if not blind and ("acknowledgements" in slots or has(get("funding_statement"))) {
    band([Acknowledgements])
    if "acknowledgements" in slots {slots.acknowledgements;parbreak()}
    if has(get("funding_statement")) {get("funding_statement");parbreak()}
  }
  if slots.bibliography not in (none,[],[ ]) {
    band([References])
    set par(justify:false,first-line-indent:0pt,leading:measure-body - 10.5pt,spacing:measure-body - 10.5pt)
    {
      slots.at("bib_manual", default: none)
      if slots.bib_entries.len()>0 {
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:18pt,leading:measure-body - 10.5pt,entry-spacing:measure-body - 10.5pt)
      }
    }
  }
  if "appendix" in slots {slots.appendix}
}
