
#import "/__oni__/prelude.typ": latin-sans
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let get(k)=meta.at(k,default:"")
  let has(v)=v not in ("",none,[],())
  let blind=get("is_blind")==true
  let a=if blind {()} else {meta.at("authors",default:())}
  let nm(x)=if has(x.at("name_en",default:"")) {x.name_en} else {x.name}
  let af(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let all=a.map(af).flatten()
  let group(x)=af(x).map(u=>u.name).dedup()
  let unit(k)={
    let e=all.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if e==none {k} else {e.name_en}
  }
  let body-font=latin-sans.at(2)
  let head-font=latin-sans.at(2)
  let email(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  set document(title:meta.title,author:a.map(nm))
  set page(width:594.95pt,height:841.9pt,margin:(top:90pt,bottom:90pt,x:72pt))
  set text(font:body-font,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en",region:"AU")
  set par(leading:2.23pt,spacing:14.46pt,justify:false,first-line-indent:0pt)
  let head(c,size:12pt)=block(width:100%,above:11.5pt,below:11.5pt,sticky:true,
    align(left,text(font:head-font,size:size,top-edge:size,bottom-edge:0pt,weight:"bold",c)))
  set heading(numbering:none)
  show heading:it=>if it.level<=2 {head(it.body,size:if it.level==1 {12pt} else {10pt})} else {
    block(sticky:true,above:11.5pt,below:11.5pt,text(font:body-font,size:11pt,top-edge:11pt,bottom-edge:0pt,it.body))
  }
  show ref:it=>{
    let e=it.element
    if it.form=="normal" and e!=none and e.func()==heading {link(e.location(),e.body)} else {it}
  }
  set list(indent:6.3mm,body-indent:4pt,tight:true)
  set enum(indent:6.3mm,body-indent:4pt,tight:true)
  show table:set par(leading:1.5pt,spacing:1.5pt)
  set table(stroke:(_,y)=>(top:if y==0{.45pt},bottom:if y==0{.35pt}),inset:(x:4pt,y:2pt))
  show table:it=>block(width:auto,breakable:true,stroke:(bottom:.45pt),it)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,{
    let n=if it.numbering==none {[]} else {[ #it.counter.display(it.numbering)]}
    if it.kind==table {[#it.supplement#n#linebreak()#emph(it.body)]}
    else {[#emph([#it.supplement#n.]) #it.body]}
  }))
  set figure(gap:4pt)
  align(left,text(font:head-font,size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",meta.title))
  v(11.5pt)
  if a.len()>0 {
    for g in a.map(group).dedup() {
      block(above:0pt,below:11.5pt,align(left,{
        set par(spacing:1.5pt)
        strong(a.filter(x=>group(x)==g).map(nm).join(", "))
        if g.len()>0 {linebreak();g.map(unit).join("; ")}
      }))
    }
  }
  if "abstract" in slots {
    block(inset:(x:10mm),{
      set par(leading:1.5pt,spacing:1.5pt,justify:false)
      slots.abstract
    })
  }
  let notes=if has(get("practice_notes")) {get("practice_notes").split("\n").filter(x=>x!="")} else {()}
  if notes.len()>0 {
    block(width:100%,above:11.5pt,below:1.5pt,sticky:true,emph[Implications for practice or policy])
    list(..notes,indent:18pt,body-indent:14.4pt,tight:true)
  }
  if has(get("keywords_list")) {
    block(inset:(x:10mm),above:11.5pt,below:11.5pt,{
      set par(leading:1.5pt,spacing:1.5pt,justify:true)
      [#emph[Keywords:] #get("keywords_list").join(", ")]
    })
  }
  slots.body
  if not blind and has(get("author_contributions")) {head([Author contributions]);par(get("author_contributions"))}
  if not blind and "acknowledgements" in slots {head([Acknowledgements]);slots.acknowledgements}
  let correspond=a.filter(x=>x.at("corresponding",default:false) and has(x.at("email",default:"")))
  if correspond.len()>0 or (not blind and has(get("correspondence_details"))) {
    head([Corresponding author])
    for x in correspond {par([#nm(x), #email(x.email)])}
    if has(get("correspondence_details")) {
      for x in get("correspondence_details").split("\n").filter(x=>x!="") {par(x)}
    }
  }
  if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
    head([References])
    slots.at("bib_manual", default: none)
    oni-bib-default(entries:slots.bib_entries,mode:"hanging",hanging-indent:36pt,leading:1.5pt,entry-spacing:1.5pt)
  }
  if has(slots.at("appendix",default:none)) {
    let k=counter("ajet-appendix")
    let is-head(c)=c.func()==heading and c.fields().at("level",default:c.fields().at("depth",default:1))==1
    let atoms=if slots.appendix.func()==[].func(){slots.appendix.children}else{(slots.appendix,)}
    let total=atoms.filter(is-head).len()
    let first=atoms.position(is-head)
    let restart()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    let appnum(n)=numbering("A1",calc.max(1,k.get().first()),n)
    restart()
    set figure(numbering:appnum)
    set math.equation(numbering:n=>[(#appnum(n))])
    show heading.where(level:1): e=>{
      k.step()
      context {
        if k.get().first()>1 {restart()}
        let name=if total>1{[Appendix #k.display("A")]}else{[Appendix]}
        head(if repr(e.body)=="[Appendix]"{name}else{[#name: #e.body]})
      }
    }
    if first==none {head([Appendix]);slots.appendix}
    else {
      let prefix=atoms.slice(0,first)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      atoms.at(first);prefix.join();atoms.slice(first+1).join()
    }
  }
}
