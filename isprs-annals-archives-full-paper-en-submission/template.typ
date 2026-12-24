#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  let get(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],())
  let blind=get("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let nm(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=aa.map(own).flatten()
  let keys=units.map(u=>u.name).dedup()
  let display(k)={
    let matches=units.filter(u=>u.name==k)
    let eng=matches.find(u=>has(u.at("name_en",default:"")))
    if eng==none {k} else {eng.name_en}
  }
  let em(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let serif=latin-serif.at(1)
  let lead=1.56pt
  let base=9pt
  let at(body,n:base)=text(font:serif,size:n,top-edge:n,bottom-edge:0pt,body)
  set document(title:meta.title,author:aa.map(nm))
  set text(font:serif,size:base,top-edge:base,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:0pt,leading:lead,spacing:base+2*lead)
  set columns(gutter:6mm)
  set page("a4",margin:(x:20mm,y:25mm),columns:2)
  let head(body,level:1)=block(width:100%,above:12.12pt,below:12.12pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    align(if level==1 {center} else {left},strong(at(body)))
  })
  set heading(numbering:"1.1")
  show heading:it=>context {
    let ns=counter(heading).at(it.location())
    let label=if it.numbering==none {[]} else {
      [#numbering(it.numbering,..ns)#if ns.len()==1 [.]#h(5pt)]
    }
    if it.level == 3 { strong(at(label + it.body)) } else { head(label+it.body,level:it.level) }
  }
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(above:12.12pt,below:12.12pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(position:bottom)
  show figure.where(kind:table): f=>{set figure.caption(position:bottom);f}
  show figure.caption:it=>block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    align(center,at([#it.supplement #it.counter.display(it.numbering). #it.body]))
  })
  set table(stroke:.5pt,inset:(x:3pt,y:2pt))
  show table:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  set footnote(numbering:"(1)")
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let start=block(width:100%,breakable:true,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    block(width:100%,below:21.12pt,sticky:true,align(center,strong(at(meta.title,n:12pt))))
    if aa.len()>0 {
      block(width:100%,below:10.56pt,align(center,aa.map(a=>{
        let tags=own(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup().join(",")
        [#nm(a)#if tags!="" {super(tags)}]
      }).join(", ",last:" and ")))
      for (i,k) in keys.enumerate() {
        let mails=aa.filter(a=>own(a).any(u=>u.name==k)).map(a=>a.at("email",default:"")).filter(has).dedup()
        block(width:100%,below:lead,align(center,[
          #super(str(i+1)) #display(k)#if mails.len()>0 { [ - #mails.map(em).join(", ")] }
        ]))
      }
      let unaff=aa.filter(a=>own(a).len()==0).map(a=>a.at("email",default:"")).filter(has).dedup()
      if unaff.len()>0 {block(width:100%,below:lead,align(center,unaff.map(em).join(", ")))}
      let addr=get("correspondence_address")
      if has(addr) {block(width:100%,below:lead,align(center,addr))}
    }
    let kw=meta.at("keywords_list",default:())
    if kw.len()>0 {block(width:100%,above:21.12pt,below:21.12pt,[#strong([Keywords:]) #kw.join(", ")])}
    if "abstract" in slots {
      block(width:100%,sticky:true,below:10.56pt,strong([Abstract]))
      set par(justify:true,first-line-indent:0pt,leading:lead,spacing:base+2*lead)
      slots.abstract
    }
  })
  let run-in(source) = {
    let tree = source.fields().at("children",default:())
    if tree.len() == 0 { source } else {
      let pending = false
      for (i,x) in tree.enumerate() {
        let next = if pending and x.func() == parbreak {
          tree.slice(i+1).find(y=>repr(y.func()) not in ("context","space"))
        } else { none }
        if next != none and repr(next.func()) in ("text","strong","emph","ref","link","styled","sequence") {
          h(.35em)
          pending = false
        }
        else {
          x
          pending = x.func() == heading and x.fields().at("depth",default:1) == 3
        }
      }
    }
  }
  let body={
    run-in(slots.body)
    if not blind and "acknowledgements" in slots {head([Acknowledgements]);slots.acknowledgements}
    if slots.bib_entries.len()>0 {
      head([References])
      {set par(first-line-indent:0pt,leading:lead,spacing:12.12pt);slots.at("bib_manual", default: none)}
      oni-bib-default(mode:"stack",entries:slots.bib_entries,leading:lead,entry-spacing:12.12pt)
    } else if slots.bibliography not in (none,[]){head([References]);slots.bibliography}
    if "appendix" in slots {head([Appendix]);slots.appendix}
  }
  context {
    if measure(start,width:170mm).height + 31.68pt < 247mm {
      place(top,scope:"parent",float:true,clearance:21.12pt,start)
      body
    } else {
      page(columns:1,start)
      body
    }
  }
}