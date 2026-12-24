#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:),slots: (:)) = {
  let get(k,d: "") = meta.at(k,default:d)
  let has(v) = v not in ("",none,(),[])
  let blind = get("is_blind") == true
  let authors = if blind {()} else {get("authors",d:())}
  let nm(a) = if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let own(a) = a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let pool = authors.map(own).flatten()
  let keys = pool.map(u=>u.name).dedup()
  let unit(k) = {
    let q=pool.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if q==none {k} else {q.name_en}
  }
  let letter(i) = numbering("a",i)
  let mail(s) = link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  set document(title:meta.title,author:authors.map(nm))
  set page("a4",columns:2,margin:72pt,footer-descent:0pt,footer:context {
    place(bottom,dy:-51.8pt,block(width:100%,align(right,text(size:12pt,top-edge:12pt,bottom-edge:0pt,counter(page).display("1")))))
  })
  set columns(gutter:35.4pt)
  set text(font:latin-serif.at(1),size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
  set par(justify:true,leading:1.55pt,spacing:1.55pt,first-line-indent:28.35pt)
  let band(c,level:1) = block(width:100%,sticky:true,above:10pt,below:6pt,{
    set par(first-line-indent:0pt,justify:false)
    set text(hyphenate:false)
    if level==1 {align(center,text(size:12pt,top-edge:12pt,upper(c)))}
    else {align(center,text(size:10pt,top-edge:10pt,emph(c)))}
  })
  set heading(numbering:none)
  show heading: h => band(h.body,level:h.level)
  show ref: r => if r.form=="normal" and r.element!=none and r.element.func()==heading {
    link(r.element.location(),r.element.body)
  } else {r}
  set math.equation(numbering:"(1)",number-align:right+bottom)
  set table(stroke:(_,y)=>(top:if y == 0 {.5pt},bottom:if y == 0 {.5pt}),inset:(x:4pt,y:3pt))
  show table: t => align(center,block(breakable:true,stroke:(bottom:.5pt),{
    set text(size:9pt,top-edge:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    t
  }))
  show figure.where(kind:table): set figure(supplement:[Table])
  show figure.where(kind:image): set figure(supplement:[Figure])
  show figure.where(kind:table): set figure.caption(position:top)
  set figure(gap:5pt)
  show figure: it=>{
    if it.scope=="parent" and it.placement!=none {pagebreak(weak:true)}
    it
  }
  show figure.caption: it => block(width:100%,sticky:it.kind==table,align(center,{
    set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    [#upper(it.supplement) #it.counter.display(it.numbering)#if it.kind==table [.] #it.body]
  }))
  let front=block(width:100%,{
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,below:19.05pt,sticky:true,align(center,move(dy:-.9pt,text(size:14pt,top-edge:14pt,meta.title))))
    if authors.len() > 0 {
      block(width:100%,above:7.05pt,below:6pt,align(center,{
        set text(size:9pt,top-edge:9pt)
        authors.map(a=>{
          let lab=own(a).map(u=>letter(keys.position(k=>k==u.name)+1)).dedup()
          let mark=lab.join(",") + if a.at("corresponding",default:false) {"*"} else {""}
          [#nm(a)#if has(mark) {super(mark)}]
        }).join([, ],last:[ & ])
      }))
      for (i,k) in keys.enumerate() {
        block(width:100%,above:if i==0 {21.8pt} else {1.35pt},below:0pt,align(center,text(size:9pt,top-edge:9pt,emph([
          #super(letter(i+1))#h(2pt)#unit(k)
        ]))))
      }
      for a in authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))) {
        block(width:100%,above:7pt,align(center,text(size:9pt,top-edge:9pt,emph([
          #super("*")Corresponding author: #mail(a.email)
        ]))))
      }
    }
    if "abstract" in slots {
      block(width:100%,above:14pt,below:12pt,sticky:true,align(center,text(size:8pt,top-edge:8pt,[ABSTRACT])))
      block(width:100%,{
        set par(justify:true)
        emph(slots.abstract)
      })
    }
    if has(get("keywords_list")) {block(width:100%,above:8pt,emph([#strong[Keywords:] #get("keywords_list").join("; ")]))}
  })
  context {
    if measure(front,width:210mm - 144pt).height < 297mm - 190pt {
      place(top,scope:"parent",float:true,clearance:12pt,front)
    } else {
      page(columns:1,front)
    }
    slots.body
    if not blind and "acknowledgements" in slots {band([Acknowledgement]);slots.acknowledgements}
    let competing=if blind {get("blind_competing_interest")} else {get("competing_interest",d:get("blind_competing_interest"))}
    if has(competing) {band([Declaration of competing interest]);par(competing)}
    if slots.bibliography not in (none,[],[ ]) {
      band([References])
      {slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(entries:slots.bib_entries,mode:"hanging",hanging-indent:28.35pt,leading:1.55pt,entry-spacing:1.55pt)}}
    }
    if "appendix" in slots {slots.appendix}
  }
}
