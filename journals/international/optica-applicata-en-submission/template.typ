#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in ("",none,[],())
  let blind=g("is_blind")==true
  let authors=if blind {()} else {meta.at("authors",default:())}
  let nm(a)={
    let s=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
    let f=a.at("family_name",default:a.at("last_name",default:""))
    if has(f) and s.ends-with(" "+f) {s.slice(0,s.len()-f.len())+upper(f)}
    else if has(f) and s.starts-with(f+" ") {upper(f)+s.slice(f.len())}
    else {s}
  }
  let aff(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=authors.map(aff).flatten()
  let keys=units.map(u=>u.name).dedup()
  let inst(k)={
    let u=units.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if u==none {k} else {u.name_en}
  }
  let font=latin-serif
  let tx(body,n:11pt)=text(font:font,size:n,top-edge:n,bottom-edge:0pt,body)
  let ind=16.5pt
  let lead=1.65pt
  let mark(n)=super(str(n))
  set document(title:meta.title,author:authors.map(nm))
  set page(width:182mm,height:257mm,margin:(x:67pt,y:84.5pt))
  set text(font:font,size:11pt,top-edge:11pt,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:ind,leading:lead,spacing:lead)
  set heading(numbering:"1.1.")
  show heading:it=>block(width:100%,above:15.5pt,below:7.1pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    strong(tx({
      if it.numbering!=none {counter(heading).display(it.numbering);h(.42em)}
      it.body
    },n:if it.level==1 {13pt} else {11pt}))
  })
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):it=>block(width:100%,above:6pt,below:6pt,pad(left:ind,align(left,it)))
  show math.equation.where(block:true):set math.equation(number-align:right)
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set align(left)
  show figure.caption:it=>align(if it.kind==table {left} else {center},{
    set par(first-line-indent:0pt,justify:it.kind!=table,leading:1.35pt,spacing:1.35pt)
    tx(it,n:9pt)
  })
  set table(align:left,stroke:(x,y)=>if y==0 {(top:.4pt,bottom:.4pt)},inset:(x:4pt,y:2pt))
  show table: it=>block(breakable:true,inset:(bottom:1pt),stroke:(bottom:.4pt),it)
  show table:set text(size:9pt,top-edge:9pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:1.35pt,spacing:1.35pt)
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==math.equation {
      link(it.target,[Eq. #numbering("(1)",counter(math.equation).at(e.location()).first())])
    } else {it}
  }
  v(66.5pt)
  block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:2.5pt,spacing:2.5pt)
    strong(tx(meta.title,n:17pt))
  })
  if authors.len()>0 {
    v(13.5pt)
    block(width:100%,{
      set par(first-line-indent:0pt,justify:false,leading:1.35pt,spacing:1.35pt)
      tx(authors.map(a=>{
        nm(a)
        if keys.len()>1 {super(aff(a).map(u=>str(keys.position(x=>x==u.name)+1)).dedup().join(","))}
        if a.at("corresponding",default:false) {super("*")}
      }).join([, ]),n:9pt)
      if keys.len()>0 {
        v(9.5pt)
        for (i,k) in keys.enumerate() {
          tx([#if keys.len()>1 {mark(i+1)}#inst(k)],n:9pt)
          parbreak()
        }
      }
      let mails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
      if mails.len()>0 {
        v(4pt)
        tx([\*Corresponding author: #mails.map(s=>link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))).join([; ])],n:9pt)
      }
    })
  }
  if "abstract" in slots {
    v(11pt)
    block(width:100%,pad(left:ind,{
      set text(font:font,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,justify:true,leading:1.35pt,spacing:1.35pt)
      slots.abstract
    }))
  }
  let keys=g("keywords_list")
  if has(keys) {
    v(10.35pt)
    block(width:100%,{
      set par(first-line-indent:0pt,justify:true,leading:1.35pt,spacing:1.35pt)
      tx([#strong[Keywords:] #keys.join(", ")],n:9pt)
    })
  }
  v(6pt)
  slots.body
  if "appendix" in slots {slots.appendix}
  if not blind and "acknowledgements" in slots {
    v(9pt)
    block(width:100%,{
      set text(font:font,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,justify:true,leading:1.35pt,spacing:1.35pt)
      emph[Acknowledgements] + [ – ] + slots.acknowledgements
    })
  }
  if (slots.bibliography not in (none,[])) {
    block(width:100%,above:12pt,below:5pt,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      strong(tx([References]))
    })
    set text(font:font,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:true,leading:1.35pt,spacing:1.35pt)
    render-bib((slots.at("bib_manual", default: none)), leading: 1.35pt, entry-spacing: 1.35pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:1.35pt,entry-spacing:1.35pt)}
  }
}
