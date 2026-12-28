#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let f(k) = meta.at(k, default: false)
  let named = not meta.is_blind
  let names = if named {meta.authors.map(a=>a.name)} else {()}
  let dep = if named {g("department")} else {""}
  let recto = meta.twoside and f("recto_sections")
  let engineer = g("degree_type")=="Engineer"
  let size = if g("type_size") in ("10","11","12"){int(g("type_size"))*1pt}else{12pt}
  let leading = if f("double_spacing"){size*1.3}else{size*.725}
  let contains(k)=k in slots and slots.at(k)!=[]
  let next()=pagebreak(weak:true,to:if recto{"odd"}else{none})
  let h(c,outlined:false)=heading(c,numbering:none,outlined:outlined)
  let front(c,body,outlined:false)={next();h(c,outlined:outlined);body}
  let list(c,sel)=context {
    if query(sel).any(it=>it.outlined){front(c,outline(title:none,target:sel))}
  }
  let base=(paper:"us-letter",binding:left,margin:if meta.twoside{
    (inside:1.5in,outside:1in,y:1in)
  }else{(left:1.5in,right:1in,y:1in)},header:none)
  let folio(n)=context align(center,text(counter(page).display(n),fill:black,size:11pt,font:latin-serif))
  set document(title:meta.title,author:names)
  set page(..base,numbering:none,footer:none)
  set text(font:(..latin-serif,..zh-serif),lang:"en",size:size,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:1.5em,all:true))
  show quote.where(block:true):set par(leading:0pt,spacing:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
  show table:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show link:l=>if (repr(l.dest).starts-with("\"https://") or repr(l.dest).starts-with("\"http://")) and l.body!=text(l.dest){
    link(l.dest,text(l.dest))
  }else{l}
  {
    set par(leading:16.3pt,spacing:16.3pt,first-line-indent:0pt)
    set text(size:11pt,weight:"regular")
    align(center,context {
      let title=block(width:100%,above:0pt,below:0pt,upper(meta.title))
      let intro=if engineer{[A THESIS]}else{[A DISSERTATION]}
      let degree=if engineer{[ENGINEER]}else{[DOCTOR OF PHILOSOPHY]}
      let center-lines=((intro,) +
        (if dep!=""{([SUBMITTED TO THE #if f("is_program") {[PROGRAM IN]} else {[DEPARTMENT OF]} #upper(dep)],)}else{()}) +
        ([AND THE COMMITTEE ON GRADUATE STUDIES],[OF STANFORD UNIVERSITY],
         [IN PARTIAL FULFILLMENT OF THE REQUIREMENTS],[FOR THE DEGREE OF],degree))
      let statement=block(width:100%,above:0pt,below:0pt,center-lines.join(linebreak()))
      let gap=calc.max(12pt,141pt - measure(title,width:6in).height)
      title
      v(gap)
      statement
      if names.len()>0 or (named and g("submission_date")!=""){
        v(calc.max(12pt,489pt - measure(title,width:6in).height - gap - measure(statement,width:6in).height))
        block(width:100%,above:0pt,below:0pt,{
          if names.len()>0{upper(names.join(", "))}
          if named and g("submission_date")!=""{if names.len()>0{linebreak()};upper(g("submission_date"))}
        })
      }
    })
  }
  let children(c)=if c.func()==[].func(){c.children}else{(c,)}
  let seq=children(slots.body)
  let has-head=seq.any(x=>x.func()==heading and x.depth==1)
  let has-front=contains("abstract") or (named and ("preface" in slots or "acknowledgements" in slots or "dedication" in slots)) or has-head
  if has-front{
    set page(..base,numbering:none,footer:folio("i"),footer-descent:.25in)
    counter(page).update(4)
    if recto{block(height:1pt,[]);pagebreak()}
    if contains("abstract"){h([Abstract]);slots.abstract}
    if named{
      for (k,t) in (("preface",[Preface]),("acknowledgements",[Acknowledgments]),("dedication",[Dedication])){
        if contains(k){front(t,slots.at(k))}
      }
    }
    if has-head{front([Table of Contents],outline(title:none,depth:4))}
    if f("list_tables"){list([List of Tables],figure.where(kind:table))}
    if f("list_illustrations"){list([List of Illustrations],figure.where(kind:image).or(figure.where(kind:"illustration")).or(figure.where(kind:"photograph")))}
    if recto{next()}
  }
  set page(..base,numbering:none,footer:folio("1"),footer-descent:.25in)
  counter(page).update(1)
  {
    set heading(numbering:"1.1")
    let started=false
    for c in seq{
      if c.func()==heading and c.depth==1{
        if started{next()}
        started=true
      }
      c
    }
  }
  if contains("appendix"){front([Appendices],{
    set par(leading:0pt,spacing:0pt)
    slots.appendix
  },outlined:true)}
  if slots.bibliography not in (none,[]){front([Bibliography],render-bib(slots.bibliography,leading:0pt),outlined:true)}
}
