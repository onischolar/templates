
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in ("",none,[],())
  let blind=g("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let name(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let af(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=aa.map(af).flatten()
  let keys=units.map(u=>u.name).dedup()
  let unit(k)={
    let u=units.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if u==none {k} else {u.name_en}
  }
  let email(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let serif=latin-serif.at(1)
  let w=482.04pt
  let row(c,s:10pt,p:11.52pt,j:false)=block(width:100%,above:0pt,below:0pt,{
    set text(font:serif,size:s,top-edge:s,bottom-edge:0pt)
    set align(left)
    set par(first-line-indent:0pt,justify:j,leading:p - s,spacing:p - s)
    c
  })
  let hd(c,a:11pt,b:5.5pt,s:11pt)=block(width:100%,above:a,below:b,sticky:true,row(smallcaps(strong(c)),s:s,p:s+1.5pt))
  set document(title:meta.title,author:aa.map(name))
  set columns(gutter:19.55pt)
  set page(width:595.32pt,height:841.92pt,columns:2,margin:56.64pt,header:none,
    footer:context if counter(page).get().first()>1 {row(align(center,counter(page).display("1")))},footer-descent:4.38%)
  set text(font:serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
  set par(leading:1.52pt,spacing:7.52pt,first-line-indent:17.9pt,justify:true)
  set heading(numbering:"1.1")
  show heading.where(depth:4):set heading(numbering:none)
  show heading.where(depth:5):set heading(numbering:none)
  show heading.where(depth:6):set heading(numbering:none)
  show ref:it=>{
    let el=it.element
    if it.form=="normal" and el!=none and el.func()==heading and (el.level>=4 or el.numbering==none) {
      link(el.location(),el.body)
    } else {it}
  }
  let join-runins(c)={
    if not c.has("children") {return c}
    let ch=c.children
    let ctx=(context []).func()
    let before=none
    for (i,el) in ch.enumerate() {
      if i>0 and el.func()==parbreak {
        if before!=none and before.func()==heading and before.depth>=4 {
          let after=ch.slice(i + 1).find(z=>z.func()!=ctx and z!=[] and z!=[ ])
          if after!=none and (after.func() in (text,strong,emph,ref,cite,link) or
            after.func()==math.equation and not after.block) {h(.33em)} else {el}
        } else {el}
      } else {el}
      if el.func()!=ctx and el!=[] and el!=[ ] {before=el}
    }
  }
  show heading:it=>context {
    if it.level>=4 {strong(it.body)}
    else {
      let label=if it.numbering!=none {counter(heading).display(it.numbering)} else {[]}
      let c=if it.level==1 {
        [#box(width:18.02pt,label)#it.body]
      } else {if label!=[] {[#label #h(.44em)]};it.body}
      if it.level==1 {hd(c)}
      else {block(width:100%,above:8pt,below:5.5pt,sticky:true,row(strong(c)))}
    }
  }
  set math.equation(numbering:"(1)",number-align:right+bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5.5pt)
  show figure:it=>{
    if it.scope=="parent" and it.placement!=none {pagebreak(weak:true)}
    it
  }
  show figure.caption:it=>{
    set par(first-line-indent:0pt,justify:false,leading:1.52pt,spacing:1.52pt)
    block(sticky:it.kind==table,align(center,strong([
      #it.supplement #if it.numbering!=none {it.counter.display(it.numbering)} #it.body
    ])))
  }
  set table(stroke:.5pt,inset:(x:4pt,y:2pt))
  show table:set par(first-line-indent:0pt,leading:1.52pt,spacing:1.52pt,justify:false)
  show footnote.entry:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)

  place(top+center,scope:"parent",float:true,clearance:0pt,block(width:w,{
    v(60.58pt)
    row(align(center,strong(meta.title)),s:16pt,p:18.5pt)
    if aa.len()>0 {
      v(16.72pt)
      row(align(center,aa.map(a=>{
        let ix=af(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup()
        let mark=a.at("corresponding",default:false)
        [#name(a)#if ix.len()>0 or mark {super([#ix.join(",")#if mark {sym.dagger}])}]
      }).join([, ])),s:11pt,p:12.6pt)
      v(16.8pt)
      for (i,k) in keys.enumerate() {
        row(align(center,emph([#super(str(i + 1)) #unit(k)])),s:9pt,p:10.44pt)
        v(1.44pt)
      }
      let es=aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
      if es.len()>0 {
        v(7.8pt)
        row(align(center,[#sym.dagger Corresponding Author Email: #emph(es.map(a=>email(a.email)).join([; ]))]),s:9pt,p:10.44pt)
      }
      v(36.83pt)
    } else {v(27pt)}
    if "abstract" in slots {
      pad(left:5.42pt,row(strong[ABSTRACT]))
      v(6pt)
      grid(columns:(344.45pt,1fr),column-gutter:0pt,
        pad(left:5.42pt,right:6pt,row(slots.abstract,j:true)),{
          if has(g("keywords_list")) {
            pad(left:5.42pt,{
              row(emph(strong[Keywords:]));v(4pt)
              for k in g("keywords_list") {row(emph(k));v(1.52pt)}
            })
          }
        })
    }
    v(17.4pt)
  }))
  join-runins(slots.body)
  if not blind and ("acknowledgements" in slots or has(g("funding_statement"))) {
    hd([Acknowledgment])
    if "acknowledgements" in slots {slots.acknowledgements}
    if has(g("funding_statement")) {par(g("funding_statement"))}
  }
  if not blind and has(g("competing_interests")) {hd([Conflict of Interest]);par(g("competing_interests"))}
  if not blind and has(g("author_contributions")) {hd([Authors Contribution]);par(g("author_contributions"))}
  if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
    hd([References])
    slots.at("bib_manual", default: none)
    oni-bib-default(entries:slots.bib_entries,mode:"hanging",hanging-indent:17.9pt,leading:1.52pt,entry-spacing:7.52pt)
  }
  if "appendix" in slots {
    set heading(numbering:none)
    slots.appendix
  }
  if "symbols" in slots {hd([Nomenclature]);slots.symbols}
}
