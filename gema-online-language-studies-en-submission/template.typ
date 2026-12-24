#import "/__oni__/prelude.typ": latin-serif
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
  let has(v)=v not in ("",none,[],())
  let blind=get("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let ser=latin-serif.at(1)
  let name(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let af(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=aa.map(af).flatten()
  let uniq=units.map(u=>u.name).dedup()
  let unit(k)={
    let x=units.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if x==none {k} else {x.name_en}
  }
  let email(a)=link("mailto:"+a.email,a.email.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let line-text(c,s:10pt,p:11.52pt,j:false)={
    set text(font:ser,size:s,top-edge:s,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:p - s,spacing:p - s,justify:j)
    c
  }
  set document(title:meta.title,author:aa.map(name))
  set page(width:596pt,height:842pt,margin:(top:72.2pt,bottom:72pt,left:72.8pt,right:71.6pt),header-ascent:50.14%,footer-descent:1.8%,
    header:context {
      align(right,line-text(counter(page).display("1")))
      align(left,line-text(emph[GEMA Online#super[®] Journal of Language Studies]))
    },
    footer:line-text([eISSN: 2550-2131#linebreak()ISSN: 1675-8021]))
  set text(font:ser,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(leading:1.8pt,spacing:1.8pt,first-line-indent:15pt,justify:true)
  let hd(c,s:10pt,above:14pt,below:11pt)=block(width:100%,above:above,below:below,sticky:true,
    align(center,line-text(upper(c),s:s,p:s+1.8pt)))
  set heading(numbering:none)
  show heading:it=>{
    if it.level < 4 {hd(it.body,s:(12pt,10pt,8pt).at(it.level - 1))}
    else {strong([#it.body.])}
  }
  show ref:it=>{
    let e=it.element
    if it.form=="normal" and e!=none and e.func()==heading {link(e.location(),e.body)} else {it}
  }
  let run-ins(c)={
    if not c.has("children") {return c}
    let a=c.children
    let prev=none
    let cx=(context []).func()
    for (i,x) in a.enumerate() {
      if x.func()==parbreak and prev!=none and prev.func()==heading and prev.depth>=4 {
        let n=a.slice(i + 1).find(k=>k.func()!=cx and k!=[] and k!=[ ])
        if n!=none and n.func() in (text,strong,emph,ref,cite,link) {h(.33em)} else {x}
      } else {x}
      if x.func()!=cx and x!=[] and x!=[ ] {prev=x}
    }
  }
  show quote.where(block:true):it=>block(inset:(x:15pt),above:7pt,below:7pt,
    line-text(it.body,s:9pt,p:10.4pt,j:true))
  show figure.where(kind:table):set figure(supplement:[TABLE])
  show figure.where(kind:image):set figure(supplement:[FIGURE])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.caption:it=>block(sticky:it.kind==table,align(center,line-text([
    #it.supplement #if it.numbering!=none {it.counter.display(it.numbering)}. #it.body
  ],s:9pt,p:10.4pt)))
  set table(inset:(x:4pt,y:4pt),stroke:.5pt)
  show table:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:1.4pt,spacing:1.4pt,justify:false)
  set footnote.entry(indent:0pt,clearance:10pt,gap:3pt,separator:line(length:38%,stroke:.4pt))
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  align(center,line-text(meta.title,s:14pt,p:16pt))
  if has(get("malay_title")) {
    v(2.2pt);align(center,line-text([(#get("malay_title"))],s:12pt,p:14pt))
  }
  if aa.len()>0 {
    v(37.4pt)
    let ids(a)=af(a).map(u=>str(uniq.position(k=>k==u.name)+1)).dedup()
    let marked=a=>a.at("corresponding",default:false) and has(a.at("email",default:""))
    let people=aa.map(a=>{
      let ns=ids(a)
      [#if ns.len()>0 and not marked(a) {super(ns.join(","))}#name(a)#if marked(a) {
        footnote(numbering:(..n)=>[#ns.join(",")\*],emph([Corresponding Author: #email(a)]))
      }]
    })
    align(center,line-text(emph(if people.len()==1 {people.first()} else {
      [#people.slice(0,-1).join([, ]) & #people.last()]
    })))
    counter(footnote).update(0)
    v(16.6pt)
    for (i,k) in uniq.enumerate() {
      align(center,line-text(emph([#super(str(i+1)) #unit(k)])))
      v(12pt)
    }
    v(17pt)
  } else {v(25pt)}
  if "abstract" in slots {
    align(center,line-text([ABSTRACT]))
    v(13.7pt)
    line-text(emph(slots.abstract),j:true)
  }
  if has(get("keywords_list")) {v(13pt);line-text(emph([#strong[Keywords:] #get("keywords_list").join("; ")]))}
  if has(get("malay_abstract")) {
    v(28pt)
    align(center,line-text([ABSTRAK]))
    v(13.7pt);line-text(emph(get("malay_abstract")),j:true)
    if has(get("malay_keywords")) {v(13pt);line-text(emph([#strong[Kata kunci:] #get("malay_keywords")]))}
  }
  v(13.8pt)
  run-ins(slots.body)
  if not blind and has(get("author_contributions")) {hd([Author contributions]);par(get("author_contributions"))}
  if not blind and ("acknowledgements" in slots or has(get("funding_statement"))) {
    hd([Acknowledgements])
    if "acknowledgements" in slots {slots.acknowledgements}
    if has(get("funding_statement")) {par(get("funding_statement"))}
  }
  if slots.at("bibliography",default:none) not in (none,[]) {
    hd([References])
    { {set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,hanging-indent:15pt);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(entries:slots.bib_entries,mode:"hanging",hanging-indent:15pt,leading:1.8pt,entry-spacing:1.8pt)}}
  }
  if "appendix" in slots {
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A")
    show heading.where(depth:1):it=>context {
      pagebreak(weak:true)
      hd([Appendix #counter(heading).display("A") #if it.body!=[] {[ — #it.body]}],s:12pt)
    }
    slots.appendix
  }
}
